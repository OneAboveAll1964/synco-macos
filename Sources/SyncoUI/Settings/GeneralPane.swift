import SwiftUI
import SyncoSettings

@MainActor
struct GeneralPane: View {
    let viewModel: AppViewModel

    var body: some View {
        Form {
            Section {
                SyncStatusRow(viewModel: viewModel)
            }
            Section {
                Picker("Direction", selection: directionBinding) {
                    ForEach(DirectionChoice.directions) { choice in
                        Text(choice.title).tag(choice)
                    }
                }
                .disabled(viewModel.document.paused)
            } footer: {
                SectionFooter("\(viewModel.direction.detail) A device with its own direction in Devices keeps it.")
            }
            Section {
                DeviceNameField(viewModel: viewModel)
                if let fingerprint = viewModel.state.identity?.fingerprint {
                    LabeledContent("Fingerprint") {
                        Text(fingerprint.grouped)
                            .monospaced()
                            .textSelection(.enabled)
                    }
                }
            } header: {
                Text("This Mac")
            } footer: {
                SectionFooter("Your other devices show this name when they find this Mac. Compare the fingerprint when you pair a new device.")
            }
            Section {
                Toggle("Open Synco at login", isOn: launchBinding)
                    .disabled(viewModel.launchAtLoginStatus == .unavailable)
                launchNote
            } header: {
                Text("Startup")
            }
        }
        .formStyle(.grouped)
        .onAppear { viewModel.refreshLaunchAtLogin() }
    }

    @ViewBuilder
    private var launchNote: some View {
        switch viewModel.launchAtLoginStatus {
        case .unavailable:
            Text("Opening at login needs Synco to run from Synco.app, not from a loose binary.")
                .foregroundStyle(.secondary)
        case .requiresApproval:
            LabeledContent("Allow Synco in Login Items to open it at login.") {
                Button("Open Login Items") { viewModel.openLoginItemsSettings() }
            }
            .foregroundStyle(.secondary)
        case .enabled, .disabled:
            EmptyView()
        }
    }

    private var directionBinding: Binding<DirectionChoice> {
        Binding(
            get: { viewModel.direction },
            set: { viewModel.setDirectionChoice($0) }
        )
    }

    private var launchBinding: Binding<Bool> {
        Binding(
            get: { viewModel.launchAtLoginStatus.isOn },
            set: { viewModel.setLaunchAtLogin($0) }
        )
    }
}
