import AppKit
import SwiftUI
import SyncoCore

@MainActor
enum DeviceMenuIcon {
    static func image(for platform: DevicePlatform) -> NSImage? {
        let renderer = ImageRenderer(content: DeviceIcon(platform: platform, size: Theme.Size.menuIcon))
        renderer.scale = NSScreen.screens.map(\.backingScaleFactor).max() ?? 1
        let image = renderer.nsImage
        image?.accessibilityDescription = platform.displayName
        return image
    }
}
