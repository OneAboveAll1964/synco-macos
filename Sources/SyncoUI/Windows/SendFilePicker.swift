import AppKit

@MainActor
enum SendFilePicker {
    static func present(onPicked: @escaping @MainActor ([URL]) -> Void) {
        let panel = NSOpenPanel()
        panel.canChooseFiles = true
        panel.canChooseDirectories = true
        panel.allowsMultipleSelection = true
        panel.message = "The selection is sent to your phone"
        panel.prompt = "Send"
        NSApp.activate(ignoringOtherApps: true)
        panel.begin { response in
            guard response == .OK, !panel.urls.isEmpty else { return }
            onPicked(panel.urls)
        }
    }
}
