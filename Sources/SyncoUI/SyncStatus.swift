import SwiftUI
import SyncoSync

struct SyncStatus: Hashable {
    let symbolName: String
    let color: Color
    let title: String
    let detail: String
}

extension SyncStatus {
    @MainActor
    init(viewModel: AppViewModel) {
        let summary = viewModel.summary
        switch StatusItemIcon.resolved(for: summary) {
        case .attention:
            let problem = viewModel.state.problem
            symbolName = "exclamationmark.triangle.fill"
            color = Theme.Palette.engaged
            title = problem?.title ?? summary.headline
            detail = problem?.detail ?? "Compare the code in the pairing window with the one on your phone."
        case .paused:
            symbolName = "pause.circle.fill"
            color = Theme.Palette.paused
            title = "Syncing is paused"
            detail = "Nothing is copied in either direction until you turn it back on."
        case .syncing:
            symbolName = "arrow.triangle.2.circlepath.circle.fill"
            color = .accentColor
            title = summary.headline
            detail = "Files and images are on their way."
        case .connected:
            let online = viewModel.pairedDevices.filter(\.status.isOnline)
            symbolName = "checkmark.circle.fill"
            color = Theme.Palette.online
            title = online.count == 1 ? "Connected to \(online[0].name)" : summary.headline
            detail = online.count == 1
                ? DirectionChoice(direction: online[0].direction, paused: false).detail
                : online.map(\.name).formatted(.list(type: .and))
        case .idle:
            symbolName = "dot.radiowaves.left.and.right"
            color = Theme.Palette.offline
            title = summary.headline
            detail = summary.isRunning
                ? "Open Synco on your phone while both devices are on the same Wi-Fi network."
                : "Your devices can't reach this Mac right now."
        }
    }
}
