import SwiftUI

@MainActor
struct DeviceNameField: View {
    let viewModel: AppViewModel

    @State private var draft = ""
    @FocusState private var isFocused: Bool

    var body: some View {
        TextField("Name on this network", text: $draft)
            .focused($isFocused)
            .onSubmit { viewModel.setDisplayName(draft) }
            .onAppear { draft = viewModel.document.displayName }
            .onChange(of: viewModel.document.displayName) { _, updated in
                draft = updated
            }
            .onChange(of: isFocused) { _, focused in
                guard !focused else { return }
                viewModel.setDisplayName(draft)
            }
    }
}
