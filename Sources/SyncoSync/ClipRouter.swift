import Foundation
import SyncoCore
import SyncoRemote
import SyncoSettings
import SyncoTransfer

public actor ClipRouter {
    public nonisolated let localDeviceID: DeviceID
    public nonisolated let peerDeviceID: DeviceID

    let transport: any ClipTransmitting
    let clipboard: any ClipboardApplying
    let transfers: TransferManager

    var policy: SyncPolicy
    var announcedCapabilities: CapsMessage?
    var pending: [ClipID: PendingInboundClip] = [:]
    var clipByTransfer: [TransferID: ClipID] = [:]
    var abortedOutgoing: Set<TransferID> = []
    let policies: PolicyExchange?
    let shizuku: ShizukuStarter
    var reports = PeerProgressReports()
    let remote = RemoteHost()
    var remoteWired = false

    public init(
        localDeviceID: DeviceID,
        peerDeviceID: DeviceID,
        transport: any ClipTransmitting,
        clipboard: any ClipboardApplying,
        transfers: TransferManager,
        policy: SyncPolicy,
        policies: PolicyExchange? = nil,
        shizuku: ShizukuStarter = ShizukuStarter()
    ) {
        self.localDeviceID = localDeviceID
        self.peerDeviceID = peerDeviceID
        self.transport = transport
        self.clipboard = clipboard
        self.transfers = transfers
        self.policy = policy
        self.policies = policies
        self.shizuku = shizuku
    }

    public func currentPolicy() -> SyncPolicy { policy }

    public func peerCapabilities() -> CapsMessage? { announcedCapabilities }

    public func update(policy: SyncPolicy) {
        self.policy = policy
    }

    public func announceCapabilities() async throws {
        try await transport.send(.caps(policy.capsMessage))
        if let exchange = policies {
            try await transport.send(.policy(await exchange.outgoing(for: peerDeviceID)))
        }
    }

    public func handle(_ message: ControlMessage) async -> SyncEvent? {
        switch message {
        case .caps(let caps):
            announcedCapabilities = caps
            return nil
        case .policy(let incoming):
            await policies?.adopt(incoming, from: peerDeviceID)
            return nil
        case .shizukuStart:
            await startShizukuOverAdb()
            return nil
        case .remoteStart(let request):
            await startRemote(request)
            return nil
        case .remoteInput(let input):
            await remote.handleInput(input)
            return nil
        case .remotePing(let probe):
            try? await transport.send(.remotePong(RemotePongMessage(probe: probe.probe)))
            return nil
        case .remoteRefresh:
            await remote.refresh()
            return nil
        case .remoteStop:
            await remote.stop()
            return nil
        case .transferProgress(let report):
            await transfers.reportPeerProgress(report.transferId, received: report.received)
            return nil
        case .clip(let clip):
            return await receive(clip)
        case .transferStart(let start):
            return await beginIncoming(start)
        case .transferEnd(let end):
            return await finishIncoming(end)
        case .transferAbort(let abort):
            return await handleAbort(abort)
        case .ack(let ack):
            return acknowledge(ack)
        default:
            return nil
        }
    }

    public func reset() async {
        await remote.stop()
        for (transferID, clipID) in clipByTransfer {
            await transfers.abortIncoming(transferID, reason: .userCancelled)
            pending.removeValue(forKey: clipID)
        }
        for transferID in abortedOutgoing {
            await transfers.abortOutgoing(transferID, reason: .userCancelled)
        }
        clipByTransfer.removeAll()
        pending.removeAll()
        abortedOutgoing.removeAll()
    }

    func acknowledge(_ ack: AckMessage) -> SyncEvent? {
        guard !ack.applied else { return nil }
        return event(.clipRejected(ack.reason ?? .userCancelled), clipID: ack.id)
    }

    func event(_ kind: SyncEvent.Kind, clipID: ClipID?) -> SyncEvent {
        SyncEvent(peerDeviceID: peerDeviceID, kind: kind, clipID: clipID)
    }
}
