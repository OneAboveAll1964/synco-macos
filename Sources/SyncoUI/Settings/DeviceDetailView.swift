import SwiftUI
import SyncoCore
import SyncoSync

@MainActor
struct DeviceDetailView: View {
    let deviceID: DeviceID
    let viewModel: AppViewModel
    let navigation: SettingsNavigation

    @State private var isConfirmingForget = false

    var body: some View {
        Group {
            if let device = viewModel.pairedDevice(deviceID) {
                form(for: device)
                    .navigationTitle(device.name)
            } else {
                ContentUnavailableView(
                    "Device Forgotten",
                    systemImage: "iphone.slash",
                    description: Text("This device is no longer paired with this Mac.")
                )
            }
        }
        .navigationBarBackButtonHidden(true)
    }

    private func form(for device: PairedDevice) -> some View {
        Form {
            Section {
                DeviceHeader(device: device)
                LabeledContent {
                    StatusBadge(text: device.status.badge, color: device.status.color)
                } label: {
                    Text("Status")
                    Text(device.isUsable ? device.status.detail : device.summary)
                }
            }
            if device.isUsable {
                DevicePolicySections(device: device, viewModel: viewModel)
            }
            DeviceFactsSection(device: device)
            Section {
                Button("Forget \(device.name)…", role: .destructive) { isConfirmingForget = true }
            }
        }
        .formStyle(.grouped)
        .confirmationDialog("Forget \(device.name)?", isPresented: $isConfirmingForget) {
            Button("Forget", role: .destructive) { forget(device) }
        } message: {
            Text("This Mac will stop syncing with it until you pair the two again.")
        }
    }

    private func forget(_ device: PairedDevice) {
        viewModel.forget(device.id)
        navigation.show(.devices)
    }
}
