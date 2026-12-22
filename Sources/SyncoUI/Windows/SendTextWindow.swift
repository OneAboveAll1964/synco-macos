import AppKit

@MainActor
final class SendTextWindow {
    private var window: NSWindow?
    private let viewModel: AppViewModel

    init(viewModel: AppViewModel) {
        self.viewModel = viewModel
    }

    func present() {
        dismiss()
        let created = HostingWindowFactory.make(
            title: "Send Text",
            closable: true,
            content: SendTextSheet(
                onSend: { [weak self] text in
                    self?.viewModel.sendText(text)
                    self?.dismiss()
                },
                onCancel: { [weak self] in self?.dismiss() }
            )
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
