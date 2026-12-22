import AppKit

@MainActor
public final class MenuBarController: NSObject, NSMenuDelegate {
    private let viewModel: AppViewModel
    private let statusItem: NSStatusItem
    private let windows: AppWindows
    private let menu = NSMenu()
    private var iconLoop: ObservationLoop?
    private var pairingLoop: ObservationLoop?
    private var installedIcon: StatusItemIcon?

    public init(viewModel: AppViewModel, statusItem: NSStatusItem? = nil) {
        self.viewModel = viewModel
        self.statusItem = statusItem ?? EarlyStatusItem.make()
        windows = AppWindows(viewModel: viewModel)
        super.init()
    }

    public func install() {
        menu.autoenablesItems = false
        menu.delegate = self
        statusItem.menu = menu
        MainMenu.install(actions: windows.actions)

        iconLoop = ObservationLoop { [weak self] in self?.refreshStatusItem() }
        pairingLoop = ObservationLoop { [weak self] in self?.refreshPairingWindow() }
    }

    public func teardown() {
        iconLoop?.cancel()
        pairingLoop?.cancel()
        iconLoop = nil
        pairingLoop = nil
        windows.dismissAll()
        NSStatusBar.system.removeStatusItem(statusItem)
    }

    public func menuNeedsUpdate(_ menu: NSMenu) {
        menu.items = StatusMenuBuilder(viewModel: viewModel, actions: windows.actions).items()
    }

    private func refreshStatusItem() {
        let summary = viewModel.summary
        let icon = StatusItemIcon.resolved(for: summary)
        statusItem.button?.toolTip = "Synco — \(summary.headline)"
        statusItem.button?.appearsDisabled = summary.isPaused
        guard icon != installedIcon else { return }
        installedIcon = icon
        statusItem.button?.image = icon.image()
    }

    private func refreshPairingWindow() {
        windows.showPairingRequests(viewModel.state.pendingPairings)
    }
}
