import SwiftUI
import SyncoSync

@MainActor
struct PeerListSection: View {
    let viewModel: AppViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.small) {
            if viewModel.state.peers.isEmpty {
                PanelEmptyNote(
                    title: "No devices found yet",
                    detail: "Open Synco on your phone while both devices are on the same Wi-Fi network."
                )
            } else {
                group("Paired", peers: viewModel.pairedPeers)
                group("Nearby", peers: viewModel.nearbyPeers)
            }
        }
    }

    @ViewBuilder
    private func group(_ title: String, peers: [PeerSnapshot]) -> some View {
        if !peers.isEmpty {
            SectionHeader(title: title)
            ForEach(peers) { peer in
                PeerRow(peer: peer, viewModel: viewModel)
            }
        }
    }
}
