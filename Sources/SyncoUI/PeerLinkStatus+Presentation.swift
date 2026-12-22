import SwiftUI
import SyncoSync

extension PeerLinkStatus {
    var badge: String {
        switch self {
        case .online: return "Connected"
        case .connecting: return "Connecting"
        case .waitingForPeer: return "Waiting"
        case .retrying: return "Retrying"
        case .unpaired: return "Not Paired"
        case .idle: return "Offline"
        case .closed: return "Disconnected"
        }
    }

    var color: Color {
        switch self {
        case .online: return Theme.Palette.online
        case .connecting, .retrying, .waitingForPeer: return Theme.Palette.engaged
        case .unpaired: return .accentColor
        case .closed: return Theme.Palette.failure
        case .idle: return Theme.Palette.offline
        }
    }

    var detail: String {
        switch self {
        case .online: return "On this network."
        case .connecting: return "Connecting."
        case .waitingForPeer: return "Waiting for it to connect."
        case .retrying(let delay): return "Trying again in \(Int(delay.components.seconds)) s."
        case .unpaired: return "Not paired."
        case .idle: return "Not on this network right now."
        case .closed(let reason): return reason.explanation
        }
    }
}
