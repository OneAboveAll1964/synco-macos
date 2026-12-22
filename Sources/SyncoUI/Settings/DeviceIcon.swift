import SwiftUI
import SyncoCore

@MainActor
struct DeviceIcon: View {
    let platform: DevicePlatform
    var size = Theme.Size.rowIcon

    var body: some View {
        SettingsIcon(symbolName: platform.symbolName, color: Theme.Palette.device, size: size)
            .accessibilityLabel(platform.displayName)
    }
}
