import AppKit
import SyncoCore
import SyncoTransfer

extension StatusMenuBuilder {
    var devices: [NSMenuItem] {
        let paired = viewModel.pairedDevices.map { device in
            deviceItem(
                device.name,
                platform: device.platform,
                badge: device.isUsable ? device.status.badge : "Needs Attention"
            ) {
                actions.openDevice(device.id)
            }
        }
        let pair = MenuAction.item("Pair with QR Code…", symbolName: "qrcode", run: actions.pairByQR)
        return [.sectionHeader(title: "Devices")] + paired + [pair]
    }

    var nearby: [NSMenuItem] {
        let found = viewModel.nearbyPeers.map { peer in
            deviceItem(peer.displayName, platform: peer.platform, badge: "Pair") {
                viewModel.beginPairing(with: peer.deviceID)
            }
        }
        return found.isEmpty ? [] : [.sectionHeader(title: "Nearby")] + found
    }

    var transfers: [NSMenuItem] {
        let active = viewModel.state.transfers.map { transfer in
            let item = MenuAction.item(
                MenuText.shortened(transfer.name),
                symbolName: transfer.direction.symbolName
            ) {
                actions.openSettings(.transfers)
            }
            item.badge = NSMenuItemBadge(string: transfer.percentage)
            return item
        }
        return active.isEmpty ? [] : [.sectionHeader(title: "Transfers")] + active
    }

    func symbol(_ name: String) -> NSImage? {
        NSImage(systemSymbolName: name, accessibilityDescription: nil)
    }

    func disabled(_ title: String) -> NSMenuItem {
        let item = NSMenuItem(title: title, action: nil, keyEquivalent: "")
        item.isEnabled = false
        return item
    }

    func submenu(_ items: [NSMenuItem]) -> NSMenu {
        let menu = NSMenu()
        menu.autoenablesItems = false
        menu.items = items
        return menu
    }

    private func deviceItem(
        _ name: String,
        platform: DevicePlatform,
        badge: String,
        run: @escaping @MainActor () -> Void
    ) -> NSMenuItem {
        let item = MenuAction.item(name, run: run)
        item.image = DeviceMenuIcon.image(for: platform)
        item.badge = NSMenuItemBadge(string: badge)
        #if compiler(>=6.4)
        if #available(macOS 27, *) {
            item.preferredImageVisibility = .visible
        }
        #endif
        return item
    }
}
