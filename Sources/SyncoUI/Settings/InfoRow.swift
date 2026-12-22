import SwiftUI

@MainActor
struct InfoRow: View {
    let symbolName: String
    let title: String
    let detail: String

    var body: some View {
        HStack(alignment: .top, spacing: Theme.Spacing.row) {
            Image(systemName: symbolName)
                .font(.system(size: Theme.Size.infoSymbol))
                .foregroundStyle(.tint)
                .frame(width: Theme.Size.infoSymbolWidth)
            VStack(alignment: .leading, spacing: Theme.Spacing.line) {
                Text(title)
                Text(detail)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, Theme.Spacing.line)
    }
}
