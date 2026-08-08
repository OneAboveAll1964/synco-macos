import SwiftUI
import SyncoSync

enum StatusPanelTab: String, CaseIterable, Identifiable {
    case devices
    case clips
    case transfers

    var id: String { rawValue }

    var title: String {
        switch self {
        case .devices: return "Devices"
        case .clips: return "Clips"
        case .transfers: return "Transfers"
        }
    }

    func label(transferCount: Int) -> String {
        guard self == .transfers, transferCount > 0 else { return title }
        return "\(title) (\(transferCount))"
    }
}

@MainActor
struct StatusPanelTabContent: View {
    let tab: StatusPanelTab
    let viewModel: AppViewModel

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.small) {
                switch tab {
                case .devices:
                    PeerListSection(viewModel: viewModel)
                case .clips:
                    if viewModel.clips.isEmpty {
                        PanelEmptyNote(title: "Nothing copied yet", detail: "Clips you copy on either device show up here.")
                    } else {
                        RecentClipsSection(clips: viewModel.clips)
                    }
                case .transfers:
                    if viewModel.state.transfers.isEmpty {
                        PanelEmptyNote(title: "No transfers right now", detail: "Files and images being moved show up here.")
                    } else {
                        TransferList(transfers: viewModel.state.transfers) { transferID in
                            viewModel.cancelTransfer(transferID)
                        }
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .scrollIndicators(.never)
        .frame(height: Theme.Size.panelTabHeight)
    }
}
