import SwiftUI

@MainActor
struct DeviceHeader: View {
    let device: PairedDevice

    var body: some View {
        HStack(spacing: Theme.Spacing.medium) {
            DeviceIcon(platform: device.platform, size: Theme.Size.detailIcon)
            VStack(alignment: .leading, spacing: Theme.Spacing.line) {
                Text(device.name)
                    .font(Theme.Typography.detailTitle)
                Text("Paired \(device.record.firstPairedAt.formatted(date: .long, time: .shortened))")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
        }
        .padding(.vertical, Theme.Spacing.tight)
    }
}
