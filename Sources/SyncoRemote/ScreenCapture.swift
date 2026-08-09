import AVFoundation
import CoreAudio
import CoreGraphics
import CoreMedia
import Foundation
import QuartzCore
import ScreenCaptureKit

public struct RemoteScreenSize: Sendable, Hashable {
    public let width: Int
    public let height: Int

    public init(width: Int, height: Int) {
        self.width = width
        self.height = height
    }
}

public struct RemoteDisplayPlan: Sendable {
    public let displayID: CGDirectDisplayID
    public let size: RemoteScreenSize
    public let bounds: CGRect

    public init(displayID: CGDirectDisplayID, size: RemoteScreenSize, bounds: CGRect) {
        self.displayID = displayID
        self.size = size
        self.bounds = bounds
    }
}

public final class ScreenCapture: NSObject, SCStreamOutput, @unchecked Sendable {
    private var stream: SCStream?
    private let onFrame: @Sendable (CVPixelBuffer, UInt64) -> Void
    private let onAudio: (@Sendable (Data, UInt64) -> Void)?
    private let queue = DispatchQueue(label: "com.shkomaghdid.synco.macos.remote.capture")
    private var pacer: DispatchSourceTimer?
    private var frameInterval: TimeInterval = 1.0 / 60.0
    private var lastBuffer: CVPixelBuffer?
    private var lastDeliveredAt: TimeInterval = 0

    public init(
        onFrame: @escaping @Sendable (CVPixelBuffer, UInt64) -> Void,
        onAudio: (@Sendable (Data, UInt64) -> Void)? = nil
    ) {
        self.onFrame = onFrame
        self.onAudio = onAudio
    }

    public static func fittedSize(
        nativeWidth: Int,
        nativeHeight: Int,
        maxWidth: Int,
        maxHeight: Int
    ) -> RemoteScreenSize {
        guard nativeWidth > 0, nativeHeight > 0 else {
            return RemoteScreenSize(width: 2, height: 2)
        }
        let scale = min(
            Double(maxWidth) / Double(nativeWidth),
            Double(maxHeight) / Double(nativeHeight),
            1.0
        )
        let width = Int((Double(nativeWidth) * scale).rounded(.down)) & ~1
        let height = Int((Double(nativeHeight) * scale).rounded(.down)) & ~1
        return RemoteScreenSize(width: max(2, width), height: max(2, height))
    }

    public static func nativePixelSize(of displayID: CGDirectDisplayID, points: CGSize) -> RemoteScreenSize {
        guard let mode = CGDisplayCopyDisplayMode(displayID), mode.pixelWidth > 0 else {
            return RemoteScreenSize(width: Int(points.width), height: Int(points.height))
        }
        return RemoteScreenSize(width: mode.pixelWidth, height: mode.pixelHeight)
    }

    public static func plan(maxWidth: Int, maxHeight: Int) async throws -> RemoteDisplayPlan {
        let content = try await SCShareableContent.excludingDesktopWindows(false, onScreenWindowsOnly: true)
        guard let display = content.displays.first else {
            throw RemoteCaptureError.noDisplay
        }
        let native = nativePixelSize(
            of: display.displayID,
            points: CGSize(width: display.width, height: display.height)
        )
        return RemoteDisplayPlan(
            displayID: display.displayID,
            size: fittedSize(
                nativeWidth: native.width,
                nativeHeight: native.height,
                maxWidth: maxWidth,
                maxHeight: maxHeight
            ),
            bounds: CGDisplayBounds(display.displayID)
        )
    }

    public func start(plan: RemoteDisplayPlan, fps: Int, audio: Bool = false) async throws {
        let content = try await SCShareableContent.excludingDesktopWindows(false, onScreenWindowsOnly: true)
        guard let display = content.displays.first(where: { $0.displayID == plan.displayID }) else {
            throw RemoteCaptureError.noDisplay
        }

        let filter = SCContentFilter(display: display, excludingApplications: [], exceptingWindows: [])
        let configuration = SCStreamConfiguration()
        configuration.width = plan.size.width
        configuration.height = plan.size.height
        configuration.backgroundColor = CGColor.black
        configuration.minimumFrameInterval = CMTime(value: 1, timescale: CMTimeScale(fps))
        configuration.pixelFormat = kCVPixelFormatType_420YpCbCr8BiPlanarFullRange
        configuration.queueDepth = 5
        configuration.showsCursor = true

        if audio {
            configuration.capturesAudio = true
            configuration.sampleRate = 48000
            configuration.channelCount = 2
            configuration.excludesCurrentProcessAudio = true
        }

        let stream = SCStream(filter: filter, configuration: configuration, delegate: nil)
        try stream.addStreamOutput(self, type: .screen, sampleHandlerQueue: queue)
        if audio {
            let audioQueue = DispatchQueue(label: "app.synco.ScreenCapture.Audio", qos: .userInteractive)
            try stream.addStreamOutput(self, type: .audio, sampleHandlerQueue: audioQueue)
        }
        try await stream.startCapture()
        self.stream = stream
        frameInterval = 1.0 / Double(max(1, fps))
        startPacer()
        await deliverFirstFrame(filter: filter, configuration: configuration)
    }

    private func deliverFirstFrame(filter: SCContentFilter, configuration: SCStreamConfiguration) async {
        for _ in 0..<3 {
            guard queue.sync(execute: { lastBuffer == nil }) else { return }
            if let sample = try? await SCScreenshotManager.captureSampleBuffer(
                contentFilter: filter,
                configuration: configuration
            ), let pixelBuffer = CMSampleBufferGetImageBuffer(sample) {
                queue.async { [weak self] in
                    guard let self, self.lastBuffer == nil else { return }
                    self.deliver(pixelBuffer)
                }
                return
            }
            try? await Task.sleep(for: .milliseconds(300))
        }
    }

    private func startPacer() {
        let timer = DispatchSource.makeTimerSource(flags: .strict, queue: queue)
        timer.schedule(deadline: .now(), repeating: frameInterval / 2, leeway: .milliseconds(1))
        timer.setEventHandler { [weak self] in
            guard let self, let buffer = self.lastBuffer,
                  CACurrentMediaTime() - self.lastDeliveredAt >= self.frameInterval * 0.95
            else {
                return
            }
            self.deliver(buffer)
        }
        timer.resume()
        pacer = timer
    }

    public func refresh() {
        queue.async { [weak self] in
            guard let self, let buffer = self.lastBuffer else { return }
            self.deliver(buffer)
        }
    }

    private func deliver(_ pixelBuffer: CVPixelBuffer) {
        lastBuffer = pixelBuffer
        lastDeliveredAt = CACurrentMediaTime()
        onFrame(pixelBuffer, UInt64(max(0, lastDeliveredAt * 1_000_000)))
    }

    public func stop() async {
        pacer?.cancel()
        pacer = nil
        queue.sync { lastBuffer = nil }
        guard let stream else { return }
        try? await stream.stopCapture()
        self.stream = nil
    }

    public func stream(_ stream: SCStream, didOutputSampleBuffer sampleBuffer: CMSampleBuffer, of type: SCStreamOutputType) {
        if type == .audio {
            guard sampleBuffer.isValid, let pcmData = convertAudioToPCM16(sampleBuffer: sampleBuffer) else { return }
            let pts = UInt64(max(0, sampleBuffer.presentationTimeStamp.seconds * 1_000_000))
            onAudio?(pcmData, pts)
            return
        }

        guard type == .screen, sampleBuffer.isValid,
              let pixelBuffer = CMSampleBufferGetImageBuffer(sampleBuffer)
        else {
            return
        }
        guard let attachments = CMSampleBufferGetSampleAttachmentsArray(sampleBuffer, createIfNecessary: false)
            as? [[SCStreamFrameInfo: Any]],
            let status = attachments.first?[.status] as? Int,
            status == SCFrameStatus.complete.rawValue
        else {
            return
        }
        deliver(pixelBuffer)
    }

    private func convertAudioToPCM16(sampleBuffer: CMSampleBuffer) -> Data? {
        let numSamples = CMSampleBufferGetNumSamples(sampleBuffer)
        guard numSamples > 0 else { return nil }

        var blockBuffer: CMBlockBuffer?
        let bufferListPtr = AudioBufferList.allocate(maximumBuffers: 2)
        defer { free(bufferListPtr.unsafeMutablePointer) }

        let status = CMSampleBufferGetAudioBufferListWithRetainedBlockBuffer(
            sampleBuffer,
            bufferListSizeNeededOut: nil,
            bufferListOut: bufferListPtr.unsafeMutablePointer,
            bufferListSize: AudioBufferList.sizeInBytes(maximumBuffers: 2),
            blockBufferAllocator: nil,
            blockBufferMemoryAllocator: nil,
            flags: 0,
            blockBufferOut: &blockBuffer
        )
        guard status == noErr else { return nil }

        guard let formatDesc = CMSampleBufferGetFormatDescription(sampleBuffer),
              let asbd = CMAudioFormatDescriptionGetStreamBasicDescription(formatDesc)?.pointee
        else { return nil }

        let isFloat = (asbd.mFormatFlags & kAudioFormatFlagIsFloat) != 0
        let isNonInterleaved = (asbd.mFormatFlags & kAudioFormatFlagIsNonInterleaved) != 0

        var pcm16 = [Int16](repeating: 0, count: numSamples * 2)

        if isFloat {
            if isNonInterleaved && bufferListPtr.count >= 2 {
                guard let leftData = bufferListPtr[0].mData,
                      let rightData = bufferListPtr[1].mData
                else { return nil }
                let leftPtr = leftData.assumingMemoryBound(to: Float32.self)
                let rightPtr = rightData.assumingMemoryBound(to: Float32.self)
                for i in 0..<numSamples {
                    let l = max(-1.0, min(1.0, leftPtr[i]))
                    let r = max(-1.0, min(1.0, rightPtr[i]))
                    pcm16[i * 2] = Int16(l * 32767.0)
                    pcm16[i * 2 + 1] = Int16(r * 32767.0)
                }
            } else if bufferListPtr.count >= 1, let data = bufferListPtr[0].mData {
                let floatPtr = data.assumingMemoryBound(to: Float32.self)
                if asbd.mChannelsPerFrame >= 2 {
                    for i in 0..<(numSamples * 2) {
                        let s = max(-1.0, min(1.0, floatPtr[i]))
                        pcm16[i] = Int16(s * 32767.0)
                    }
                } else {
                    for i in 0..<numSamples {
                        let s = max(-1.0, min(1.0, floatPtr[i]))
                        let val = Int16(s * 32767.0)
                        pcm16[i * 2] = val
                        pcm16[i * 2 + 1] = val
                    }
                }
            }
        } else {
            if isNonInterleaved && bufferListPtr.count >= 2 {
                guard let leftData = bufferListPtr[0].mData,
                      let rightData = bufferListPtr[1].mData
                else { return nil }
                let leftPtr = leftData.assumingMemoryBound(to: Int16.self)
                let rightPtr = rightData.assumingMemoryBound(to: Int16.self)
                for i in 0..<numSamples {
                    pcm16[i * 2] = leftPtr[i]
                    pcm16[i * 2 + 1] = rightPtr[i]
                }
            } else if bufferListPtr.count >= 1, let data = bufferListPtr[0].mData {
                return Data(bytes: data, count: Int(bufferListPtr[0].mDataByteSize))
            }
        }

        return pcm16.withUnsafeBytes { Data($0) }
    }
}

public enum RemoteCaptureError: Error, Sendable {
    case noDisplay
}
