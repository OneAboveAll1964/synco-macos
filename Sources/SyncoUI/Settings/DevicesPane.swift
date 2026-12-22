import SwiftUI
import SyncoCore
import SyncoSync

@MainActor
struct DevicesPane: View {
    let viewModel: AppViewModel
    let actions: AppActions
    @Bindable var navigation: SettingsNavigation

    var body: some View {
        NavigationStack(path: $navigation.devicePath) {
            Form {
                if viewModel.pairedDevices.isEmpty {
                    emptySection
                } else {
                    pairedSection
                }
                if !viewModel.nearbyPeers.isEmpty {
                    nearbySection
                }
            }
            .formStyle(.grouped)
            .navigationDestination(for: DeviceID.self) { deviceID in
                DeviceDetailView(deviceID: deviceID, viewModel: viewModel, navigation: navigation)
            }
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button(action: actions.pairByQR) {
                        Label("Pair with QR Code", systemImage: "qrcode")
                    }
                    .help("Pair with QR Code")
                }
            }
        }
    }

    private var emptySection: some View {
        Section {
            ContentUnavailableView {
                Label("No Devices Paired", systemImage: DevicePlatform.android.symbolName)
            } description: {
                Text("Open Synco on your phone while both devices are on the same Wi-Fi network, and it shows up here to pair.")
            } actions: {
                Button("Pair with QR Code…", action: actions.pairByQR)
                    .buttonStyle(.borderedProminent)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, Theme.Spacing.empty)
        }
    }

    private var pairedSection: some View {
        Section {
            ForEach(viewModel.pairedDevices) { device in
                NavigationLink(value: device.id) {
                    PairedDeviceRow(device: device)
                }
            }
        } header: {
            Text("Paired Devices")
        } footer: {
            SectionFooter("Paired devices connect by themselves whenever they're on the same network.")
        }
    }

    private var nearbySection: some View {
        Section {
            ForEach(viewModel.nearbyPeers) { peer in
                NearbyDeviceRow(peer: peer) { viewModel.beginPairing(with: peer.deviceID) }
            }
        } header: {
            Text("Nearby")
        }
    }
}
