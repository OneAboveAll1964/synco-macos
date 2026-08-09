import CoreGraphics
import CoreMedia
import QuartzCore
import Foundation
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
    private let queue = DispatchQueue(label: "com.shkomaghdid.synco.macos.remote.capture")
    private var pacer: DispatchSourceTimer?
    private var frameInterval: TimeInterval = 1.0 / 60.0
    private var lastBuffer: CVPixelBuffer?
    private var lastDeliveredAt: TimeInterval = 0

    public init(onFrame: @escaping @Sendable (CVPixelBuffer, UInt64) -> Void) {
        self.onFrame = onFrame
    }

    public static func fittedSize(display: SCDisplay, maxWidth: Int, maxHeight: Int) -> RemoteScreenSize {
        let scale = min(
            Double(maxWidth) / Double(display.width),
            Double(maxHeight) / Double(display.height),
            1.0
        )
        let width = Int((Double(display.width) * scale).rounded(.down)) & ~1
        let height = Int((Double(display.height) * scale).rounded(.down)) & ~1
        return RemoteScreenSize(width: max(2, width), height: max(2, height))
    }

    public static func plan(maxWidth: Int, maxHeight: Int) async throws -> RemoteDisplayPlan {
        let content = try await SCShareableContent.excludingDesktopWindows(false, onScreenWindowsOnly: true)
        guard let display = content.displays.first else {
            throw RemoteCaptureError.noDisplay
        }
        return RemoteDisplayPlan(
            displayID: display.displayID,
            size: fittedSize(display: display, maxWidth: maxWidth, maxHeight: maxHeight),
            bounds: CGDisplayBounds(display.displayID)
        )
    }

    public func start(plan: RemoteDisplayPlan, fps: Int) async throws {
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

        let stream = SCStream(filter: filter, configuration: configuration, delegate: nil)
        try stream.addStreamOutput(self, type: .screen, sampleHandlerQueue: queue)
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
        timer.schedule(deadline: .now(), repeating: frameInterval / 2, leeway: .milliseconds(2))
        timer.setEventHandler { [weak self] in
            guard let self, let buffer = self.lastBuffer,
                  CACurrentMediaTime() - self.lastDeliveredAt >= self.frameInterval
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

}

public enum RemoteCaptureError: Error, Sendable {
    case noDisplay
}
