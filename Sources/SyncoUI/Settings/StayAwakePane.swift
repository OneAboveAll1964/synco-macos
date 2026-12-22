import SwiftUI

@MainActor
struct StayAwakePane: View {
    let viewModel: AppViewModel

    var body: some View {
        Form {
            Section {
                Toggle(isOn: awakeBinding) {
                    Text("Keep this Mac awake")
                    Text("The display stays on and the Mac never sleeps on its own, so you can reach it at any time.")
                }
                Toggle(isOn: lidBinding) {
                    Text("Stay awake with the lid closed")
                    Text("Turning this on asks for your administrator password once, because it changes a system power setting.")
                }
                .disabled(!viewModel.document.keepAwake)
            }
        }
        .formStyle(.grouped)
    }

    private var awakeBinding: Binding<Bool> {
        Binding(
            get: { viewModel.document.keepAwake },
            set: { viewModel.setKeepAwake($0) }
        )
    }

    private var lidBinding: Binding<Bool> {
        Binding(
            get: { viewModel.document.keepAwakeWithLidClosed },
            set: { viewModel.setKeepAwakeWithLidClosed($0) }
        )
    }
}
