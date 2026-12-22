import SwiftUI
import SyncoSync

@MainActor
struct ClipRow: View {
    let clip: ClipHistoryEntry

    @State private var isCopied = false

    private static let copiedTime = Duration.seconds(2)

    var body: some View {
        HStack(spacing: Theme.Spacing.row) {
            Image(systemName: clip.symbolName)
                .foregroundStyle(.tint)
                .frame(width: Theme.Size.infoSymbolWidth)
            VStack(alignment: .leading, spacing: Theme.Spacing.line) {
                Text(clip.singleLine)
                    .lineLimit(2)
                Text("\(clip.origin) · \(clip.at.formatted(date: .omitted, time: .shortened))")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Button(action: copy) {
                Image(systemName: isCopied ? "checkmark" : "doc.on.doc")
            }
            .buttonStyle(.borderless)
            .help(isCopied ? "Copied" : "Copy")
            .accessibilityLabel(isCopied ? "Copied" : "Copy")
        }
        .padding(.vertical, Theme.Spacing.line)
        .task(id: isCopied) {
            guard isCopied else { return }
            try? await Task.sleep(for: Self.copiedTime)
            isCopied = false
        }
    }

    private func copy() {
        ClipboardCopy.copy(clip.text)
        isCopied = true
    }
}
