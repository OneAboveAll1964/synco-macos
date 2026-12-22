import SwiftUI
import SyncoSync

@MainActor
struct NearbyDeviceRow: View {
    let peer: PeerSnapshot
    let onPair: @MainActor () -> Void

    var body: some View {
        HStack(spacing: Theme.Spacing.row) {
            DeviceIcon(platform: peer.platform)
            VStack(alignment: .leading, spacing: Theme.Spacing.line) {
                Text(peer.displayName)
                if let fingerprint = peer.fingerprint {
                    Text(fingerprint.grouped)
                        .font(.caption.monospaced())
                        .foregroundStyle(.secondary)
                }
            }
            Spacer()
            Button("Pair", action: onPair)
        }
        .padding(.vertical, Theme.Spacing.line)
    }
}
