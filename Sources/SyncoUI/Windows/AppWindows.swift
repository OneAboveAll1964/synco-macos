import AppKit
import SyncoCore
import SyncoSync

@MainActor
final class AppWindows {
    private let viewModel: AppViewModel
    private let settings: SettingsWindowController
    private let pairing: PairingWindowController
    private let qrPairing = QRPairingWindow()
    private let sendText: SendTextWindow

    init(viewModel: AppViewModel) {
        self.viewModel = viewModel
        settings = SettingsWindowController(viewModel: viewModel)
        pairing = PairingWindowController(viewModel: viewModel)
        sendText = SendTextWindow(viewModel: viewModel)
    }

    var actions: AppActions {
        AppActions(
            sendText: { [weak self] in self?.sendText.present() },
            sendFiles: { [weak self] in self?.pickFiles() },
            pairByQR: { [weak self] in self?.showQRCode() },
            openSettings: { [weak self] pane in self?.openSettings(pane) },
            openDevice: { [weak self] deviceID in self?.openDevice(deviceID) },
            showAbout: { AboutPanel.show() },
            quit: { NSApp.terminate(nil) }
        )
    }

    func showPairingRequests(_ requests: [PairingRequestSnapshot]) {
        pairing.sync(with: requests)
    }

    func dismissAll() {
        pairing.dismiss()
        qrPairing.dismiss()
        sendText.dismiss()
        settings.close()
    }

    private func openSettings(_ pane: SettingsPane?) {
        settings.show(pane, actions: actions)
    }

    private func openDevice(_ deviceID: DeviceID) {
        settings.show(deviceID, actions: actions)
    }

    private func pickFiles() {
        SendFilePicker.present { [viewModel] urls in viewModel.sendFiles(urls) }
    }

    private func showQRCode() {
        viewModel.beginQRPairing { [qrPairing] code in qrPairing.present(code) }
    }
}
