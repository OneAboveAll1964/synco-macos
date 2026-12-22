import AppKit
import SwiftUI
import SyncoCore

@MainActor
final class SettingsWindowController: NSObject, NSWindowDelegate {
    private static let autosaveName = "SyncoSettings"

    private let viewModel: AppViewModel
    private let navigation = SettingsNavigation()
    private var window: NSWindow?

    init(viewModel: AppViewModel) {
        self.viewModel = viewModel
        super.init()
    }

    func show(_ pane: SettingsPane?, actions: AppActions) {
        if let pane { navigation.show(pane) }
        present(actions: actions)
    }

    func show(_ deviceID: DeviceID, actions: AppActions) {
        navigation.show(deviceID)
        present(actions: actions)
    }

    func close() {
        window?.close()
        window = nil
    }

    func windowWillClose(_ notification: Notification) {
        navigation.clearHistory()
        NSApp.setActivationPolicy(.accessory)
    }

    private func present(actions: AppActions) {
        let window = window ?? make(actions: actions)
        let isOpening = !window.isVisible
        self.window = window
        NSApp.setActivationPolicy(.regular)
        WindowPresenter.bringToFront(window)
        if isOpening { window.makeFirstResponder(nil) }
    }

    private func make(actions: AppActions) -> NSWindow {
        let content = SettingsView(viewModel: viewModel, actions: actions, navigation: navigation)
        let window = NSWindow(contentViewController: NSHostingController(rootView: content))
        window.title = viewModel.title(of: navigation.place)
        window.styleMask = [.titled, .closable, .miniaturizable, .resizable, .fullSizeContentView]
        window.toolbarStyle = .unified
        window.setContentSize(Theme.Size.settingsWindow)
        window.contentMinSize = Theme.Size.settingsWindowMinimum
        window.isReleasedWhenClosed = false
        window.setFrameAutosaveName(Self.autosaveName)
        window.delegate = self
        if !window.setFrameUsingName(Self.autosaveName) { window.center() }
        return window
    }
}
