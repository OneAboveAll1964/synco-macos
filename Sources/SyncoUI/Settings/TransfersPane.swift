import Foundation
import SwiftUI
import SyncoTransfer

@MainActor
struct TransfersPane: View {
    let viewModel: AppViewModel
    let actions: AppActions

    var body: some View {
        Form {
            Section("In Progress") {
                if viewModel.state.transfers.isEmpty {
                    ContentUnavailableView(
                        "No Transfers",
                        systemImage: SettingsPane.transfers.symbolName,
                        description: Text("Files and images being moved show up here.")
                    )
                    .frame(maxWidth: .infinity)
                } else {
                    ForEach(viewModel.state.transfers) { transfer in
                        TransferRow(transfer: transfer) {
                            viewModel.cancelTransfer(transfer.transferID)
                        }
                    }
                }
            }
            Section {
                Picker("Largest item to accept", selection: blobSizeBinding) {
                    ForEach(BlobSizeOption.allCases) { option in
                        Text(option.title).tag(option)
                    }
                }
                LabeledContent {
                    Button("Reveal in Finder") { viewModel.revealReceivedFolder() }
                } label: {
                    Text("Received files")
                    Text(receivedFolder)
                        .textSelection(.enabled)
                }
            } header: {
                Text("Receiving")
            } footer: {
                SectionFooter("Images and files above this size are refused instead of filling your disk.")
            }
        }
        .formStyle(.grouped)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button(action: actions.sendFiles) {
                    Label("Send Files", systemImage: "doc.badge.arrow.up")
                }
                .help("Send Files to Your Phone")
            }
        }
    }

    private var receivedFolder: String {
        let path = viewModel.receivedDirectory.path(percentEncoded: false)
        return NSString(string: path).abbreviatingWithTildeInPath
    }

    private var blobSizeBinding: Binding<BlobSizeOption> {
        Binding(
            get: { BlobSizeOption.nearest(viewModel.document.maxBlobBytes) },
            set: { viewModel.setMaxBlobBytes($0.rawValue) }
        )
    }
}
