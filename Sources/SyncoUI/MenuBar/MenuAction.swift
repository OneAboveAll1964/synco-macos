import AppKit

@MainActor
final class MenuAction: NSObject {
    private let run: @MainActor () -> Void

    private init(run: @escaping @MainActor () -> Void) {
        self.run = run
    }

    static func item(
        _ title: String,
        symbolName: String? = nil,
        key: String = "",
        run: @escaping @MainActor () -> Void
    ) -> NSMenuItem {
        let action = MenuAction(run: run)
        let item = NSMenuItem(title: title, action: #selector(fire), keyEquivalent: key)
        item.target = action
        item.representedObject = action
        item.image = symbolName.flatMap {
            NSImage(systemSymbolName: $0, accessibilityDescription: nil)
        }
        return item
    }

    @objc private func fire() {
        run()
    }
}
