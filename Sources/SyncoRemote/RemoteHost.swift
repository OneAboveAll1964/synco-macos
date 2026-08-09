import CoreGraphics
import CoreMedia
import Foundation
import SyncoCore

public actor RemoteHost {
    public weak var delegate: RemoteHostDelegate?

    private var capture: ScreenCapture?
    private var encoder: H264Encoder?
    private var injector: RemoteInputInjector?
    private let fragmenter = MediaFrameFragmenter()
    private var seq: UInt32 = 0
    private var active = false
    private var starting = false
    private var pendingStop = false
    private var audioSeq: UInt32 = 0
    private var picturePump: Task<Void, Never>?
    private var pictureFeed: AsyncStream<EncodedPicture>.Continuation?

    public init() {}

    public func setDelegate(_ delegate: RemoteHostDelegate) {
        self.delegate = delegate
    }

    public func start(_ request: RemoteStartMessage) async {
        guard !active, !starting else {
            await delegate?.remoteHost(self, didRejectWith: RemoteRejectMessage(reason: .busy))
            return
        }
        guard RemoteScreenPermission.current() == .granted else {
            RemoteScreenPermission.request()
            await delegate?.remoteHost(self, didRejectWith: RemoteRejectMessage(reason: .screenPermission))
            return
        }
        let inputWanted = request.input
        let inputGranted = RemoteInputPermission.current() == .granted
        if inputWanted, !inputGranted {
            RemoteInputPermission.request()
        }
        starting = true
        do {
            try await beginCapture(request: request, input: inputWanted && inputGranted)
        } catch {
            await delegate?.remoteHost(self, didRejectWith: RemoteRejectMessage(reason: .screenPermission))
        }
        starting = false
        if pendingStop {
            pendingStop = false
            await stop()
        }
    }

    private func beginCapture(request: RemoteStartMessage, input: Bool) async throws {
        let plan = try await ScreenCapture.plan(maxWidth: request.maxWidth, maxHeight: request.maxHeight)
        let size = plan.size
        let audioWanted = request.audio ?? false

        let (pictures, yieldPicture) = AsyncStream<EncodedPicture>.makeStream(bufferingPolicy: .unbounded)
        pictureFeed = yieldPicture
        picturePump = Task { [weak self] in
            for await picture in pictures {
                await self?.onEncoded(picture)
            }
        }
        let encoder = H264Encoder(width: size.width, height: size.height, fps: request.fps) { picture in
            yieldPicture.yield(picture)
        }
        guard encoder.start() else { throw RemoteCaptureError.noDisplay }
        let capture = ScreenCapture(
            onFrame: { [encoder] pixelBuffer, pts in
                encoder.encode(pixelBuffer, ptsMicros: pts)
            },
            onAudio: { [weak self] data, pts in
                Task { await self?.onAudio(data, ptsMicros: pts) }
            }
        )
        try await capture.start(plan: plan, fps: request.fps, audio: audioWanted)
        self.capture = capture
        self.encoder = encoder
        if input {
            injector = await RemoteInputInjector(bounds: plan.bounds)
        }
        active = true
        seq = 0
        audioSeq = 0
        await delegate?.remoteHost(self, didAcceptWith: RemoteAcceptMessage(
            width: size.width, height: size.height, fps: request.fps, input: input, audio: audioWanted
        ))
    }

    public func stop() async {
        if starting {
            pendingStop = true
            return
        }
        guard active else { return }
        active = false
        await capture?.stop()
        encoder?.stop()
        pictureFeed?.finish()
        pictureFeed = nil
        picturePump?.cancel()
        picturePump = nil
        capture = nil
        encoder = nil
        injector = nil
        await delegate?.remoteHostDidStop(self)
    }

    public func refresh() {
        guard active else { return }
        encoder?.forceKeyframe()
        capture?.refresh()
    }

    public func handleInput(_ message: RemoteInputMessage) async {
        guard let injector else { return }
        for event in message.events {
            await injector.inject(event)
        }
    }

    private func onEncoded(_ picture: EncodedPicture) async {
        guard active else { return }
        if !picture.isConfig { seq &+= 1 }
        for frame in fragmenter.fragments(for: picture, seq: seq) {
            await delegate?.remoteHost(self, didProduce: frame)
        }
    }

    private func onAudio(_ data: Data, ptsMicros: UInt64) async {
        guard active else { return }
        let frame = MediaFrame(stream: audioStream, flags: 0, seq: audioSeq, ptsMicros: ptsMicros, data: data)
        audioSeq &+= 1
        await delegate?.remoteHost(self, didProduce: frame)
    }

    private let audioStream: UInt8 = 1
}
