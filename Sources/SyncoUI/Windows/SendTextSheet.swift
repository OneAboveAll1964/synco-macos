import SwiftUI

@MainActor
struct SendTextSheet: View {
    let onSend: (String) -> Void
    let onCancel: () -> Void

    @State private var draft = ""
    @FocusState private var isFocused: Bool

    var body: some View {
        DialogLayout(
            title: "Send Text",
            message: "It lands on your phone's clipboard."
        ) {
            SettingsIcon(
                symbolName: "character.cursor.ibeam",
                color: SettingsPane.clips.color,
                size: Theme.Size.detailIcon
            )
        } content: {
            TextEditor(text: $draft)
                .font(.body)
                .scrollContentBackground(.hidden)
                .padding(Theme.Spacing.small)
                .frame(height: Theme.Size.textEditorHeight)
                .background(Color(nsColor: .textBackgroundColor), in: field)
                .overlay(field.strokeBorder(Color(nsColor: .separatorColor)))
                .focused($isFocused)
        } buttons: {
            Button("Cancel", role: .cancel, action: onCancel)
                .keyboardShortcut(.cancelAction)
            Spacer()
            Button("Send") { onSend(draft) }
                .keyboardShortcut(.defaultAction)
                .disabled(draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
        }
        .onAppear { isFocused = true }
    }

    private var field: RoundedRectangle {
        RoundedRectangle(cornerRadius: Theme.Radius.field, style: .continuous)
    }
}
