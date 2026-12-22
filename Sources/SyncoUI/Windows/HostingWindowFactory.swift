import AppKit
import SwiftUI

@MainActor
enum HostingWindowFactory {
    static func make(title: String, closable: Bool, content: some View) -> NSWindow {
        let controller = NSHostingController(rootView: content)
        controller.sizingOptions = [.preferredContentSize]
        let window = NSWindow(contentViewController: controller)
        window.styleMask = closable
            ? [.titled, .closable, .fullSizeContentView]
            : [.titled, .fullSizeContentView]
        window.title = title
        window.titleVisibility = .hidden
        window.titlebarAppearsTransparent = true
        window.isMovableByWindowBackground = true
        window.isReleasedWhenClosed = false
        window.collectionBehavior = [.moveToActiveSpace, .fullScreenAuxiliary]
        window.center()
        return window
    }
}
