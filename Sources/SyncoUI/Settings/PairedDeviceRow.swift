import SwiftUI

@MainActor
struct PairedDeviceRow: View {
    let device: PairedDevice

    private static let offlineOpacity = 0.5

    var body: some View {
        HStack(spacing: Theme.Spacing.row) {
            DeviceIcon(platform: device.platform)
                .opacity(device.status.isOnline ? 1 : Self.offlineOpacity)
            VStack(alignment: .leading, spacing: Theme.Spacing.line) {
                Text(device.name)
                Text(device.summary)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
            Spacer()
            if device.isUsable {
                StatusBadge(text: device.status.badge, color: device.status.color)
            } else {
                StatusBadge(text: "Needs Attention", color: Theme.Palette.failure)
            }
        }
        .padding(.vertical, Theme.Spacing.line)
    }
}
