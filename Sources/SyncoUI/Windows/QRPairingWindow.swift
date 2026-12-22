import AppKit
import SyncoSync

@MainActor
final class QRPairingWindow {
    private var window: NSWindow?

    func present(_ code: QRPairingCode) {
        dismiss()
        let created = HostingWindowFactory.make(
            title: "Pair with a QR Code",
            closable: true,
            content: QRPairingSheet(code: code) { [weak self] in self?.dismiss() }
        )
        created.level = .floating
        window = created
        WindowPresenter.bringToFront(created)
    }

    func dismiss() {
        window?.close()
        window = nil
    }
}
