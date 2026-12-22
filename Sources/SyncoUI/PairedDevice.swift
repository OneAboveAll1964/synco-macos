import Foundation
import SyncoCore
import SyncoSettings
import SyncoSync

struct PairedDevice: Identifiable, Hashable {
    let record: TrustedPeerRecord
    let peer: PeerSnapshot?
    let policy: PeerDirectionPolicy

    var id: DeviceID { record.deviceID }
    var name: String { peer?.displayName ?? record.displayName }
    var platform: DevicePlatform { record.platform }
    var isUsable: Bool { record.isUsable }
    var status: PeerLinkStatus { peer?.status ?? .idle }
    var direction: SyncDirection { SyncDirection(policy: policy) }

    var summary: String {
        guard isUsable else { return "Its identity key no longer matches. Forget it and pair again." }
        guard !policy.allowsNothing else { return "Nothing is copied" }
        guard policy.send != policy.receive else {
            return "\(direction.title) · \(CapabilityList.string(policy.send))"
        }
        guard direction == .bidirectional else {
            let flags = direction == .sendOnly ? policy.send : policy.receive
            return "\(direction.title) · \(CapabilityList.string(flags))"
        }
        return "Sends \(CapabilityList.string(policy.send)) · Receives \(CapabilityList.string(policy.receive))"
    }
}
