import SwiftUI

@MainActor
struct SyncStatusRow: View {
    let viewModel: AppViewModel

    var body: some View {
        let status = SyncStatus(viewModel: viewModel)
        HStack(spacing: Theme.Spacing.medium) {
            Image(systemName: status.symbolName)
                .font(.system(size: Theme.Size.statusSymbol, weight: .medium))
                .foregroundStyle(status.color.gradient)
                .frame(width: Theme.Size.statusSymbolWidth)
            VStack(alignment: .leading, spacing: Theme.Spacing.line) {
                Text(status.title)
                    .font(.headline)
                Text(status.detail)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer()
            Toggle("Sync clipboards", isOn: syncingBinding)
                .labelsHidden()
                .toggleStyle(.switch)
        }
        .padding(.vertical, Theme.Spacing.tight)
    }

    private var syncingBinding: Binding<Bool> {
        Binding(
            get: { !viewModel.document.paused },
            set: { viewModel.setPaused(!$0) }
        )
    }
}
