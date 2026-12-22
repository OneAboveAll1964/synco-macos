import SwiftUI
import SyncoTransfer

@MainActor
struct TransferRow: View {
    let transfer: TransferProgress
    let onCancel: @MainActor () -> Void

    var body: some View {
        HStack(spacing: Theme.Spacing.row) {
            Image(systemName: transfer.direction.symbolName)
                .font(.system(size: Theme.Size.infoSymbol))
                .foregroundStyle(.tint)
                .frame(width: Theme.Size.infoSymbolWidth)
            VStack(alignment: .leading, spacing: Theme.Spacing.line) {
                Text(transfer.name)
                    .lineLimit(1)
                    .truncationMode(.middle)
                ProgressView(value: transfer.fraction)
                    .progressViewStyle(.linear)
                Text(ByteSizeText.progress(
                    transferred: transfer.transferredBytes,
                    total: transfer.totalBytes
                ))
                .font(.caption.monospacedDigit())
                .foregroundStyle(.secondary)
            }
            Button(action: onCancel) {
                Image(systemName: "xmark.circle.fill")
                    .foregroundStyle(.secondary)
            }
            .buttonStyle(.borderless)
            .help("Cancel this transfer")
            .accessibilityLabel("Cancel transfer of \(transfer.name)")
        }
        .padding(.vertical, Theme.Spacing.line)
    }
}
