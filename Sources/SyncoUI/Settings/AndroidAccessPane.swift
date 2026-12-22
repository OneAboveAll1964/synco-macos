import SwiftUI
import SyncoSync

@MainActor
struct AndroidAccessPane: View {
    let viewModel: AppViewModel

    @State private var hasAdb = true

    var body: some View {
        Form {
            Section {
                Toggle(isOn: allowBinding) {
                    Text("Let a paired phone start Shizuku over adb")
                    Text("Shizuku has to be restarted after every phone reboot. With this on, the phone can ask this Mac to run that one command over adb while it is plugged in.")
                }
                .disabled(!hasAdb)
                if !hasAdb {
                    Text("Install the Android platform tools to use this. Synco looks for adb in Homebrew's bin folder and in the Android SDK.")
                        .foregroundStyle(.secondary)
                }
            } header: {
                Text("Android Clipboard Access")
            } footer: {
                SectionFooter("Only devices you have already paired can ask, and nothing else can be run.")
            }
        }
        .formStyle(.grouped)
        .onAppear { hasAdb = AdbLocator.locate() != nil }
    }

    private var allowBinding: Binding<Bool> {
        Binding(
            get: { viewModel.document.allowsAdbShizukuStart },
            set: { viewModel.setAllowsAdbShizukuStart($0) }
        )
    }
}
