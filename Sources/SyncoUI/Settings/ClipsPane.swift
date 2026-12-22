import SwiftUI
import SyncoSync

@MainActor
struct ClipsPane: View {
    let viewModel: AppViewModel
    let actions: AppActions

    var body: some View {
        Form {
            if viewModel.clips.isEmpty {
                Section {
                    ContentUnavailableView(
                        "Nothing Copied Yet",
                        systemImage: "doc.on.clipboard",
                        description: Text("Text and links you copy on either device show up here.")
                    )
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, Theme.Spacing.empty)
                }
            } else {
                ForEach(ClipDay.grouping(viewModel.clips)) { day in
                    Section(day.title) {
                        ForEach(day.clips, id: \.self) { ClipRow(clip: $0) }
                    }
                }
            }
        }
        .formStyle(.grouped)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button(action: actions.sendText) {
                    Label("Send Text", systemImage: "character.cursor.ibeam")
                }
                .help("Send Text to Your Phone")
            }
        }
    }
}
