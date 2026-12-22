import SwiftUI
import SyncoCore
import SyncoSync

@MainActor
struct DevicePolicySections: View {
    let device: PairedDevice
    let viewModel: AppViewModel

    var body: some View {
        Section {
            Picker("Direction", selection: directionBinding) {
                ForEach(SyncDirection.allCases) { direction in
                    Text(direction.title).tag(direction)
                }
            }
        } footer: {
            SectionFooter("What you change here changes on \(device.name) too.")
        }
        Section("Send to \(device.name)") {
            ForEach(ClipTypeCategory.allCases) { category in
                Toggle(category.title, isOn: sendBinding(for: category))
            }
        }
        .disabled(viewModel.document.paused)
        Section("Receive from \(device.name)") {
            ForEach(ClipTypeCategory.allCases) { category in
                Toggle(category.title, isOn: receiveBinding(for: category))
            }
        }
        .disabled(viewModel.document.paused)
    }

    private var directionBinding: Binding<SyncDirection> {
        Binding(
            get: { device.direction },
            set: { viewModel.setDirection($0, for: device.id) }
        )
    }

    private func sendBinding(for category: ClipTypeCategory) -> Binding<Bool> {
        Binding(
            get: { category.isEnabled(in: device.policy.send) },
            set: { viewModel.setSending($0, of: category, for: device.id) }
        )
    }

    private func receiveBinding(for category: ClipTypeCategory) -> Binding<Bool> {
        Binding(
            get: { category.isEnabled(in: device.policy.receive) },
            set: { viewModel.setReceiving($0, of: category, for: device.id) }
        )
    }
}
