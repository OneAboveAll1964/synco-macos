import SwiftUI

@MainActor
struct DialogLayout<Header: View, Content: View, Buttons: View>: View {
    let title: String
    let message: String
    @ViewBuilder let header: Header
    @ViewBuilder let content: Content
    @ViewBuilder let buttons: Buttons

    var body: some View {
        VStack(spacing: Theme.Spacing.dialog) {
            header
            VStack(spacing: Theme.Spacing.tight) {
                Text(title)
                    .font(.headline)
                Text(message)
                    .font(.callout)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .multilineTextAlignment(.center)
            content
            HStack { buttons }
        }
        .padding([.horizontal, .bottom], Theme.Spacing.empty)
        .frame(width: Theme.Size.dialogWidth)
    }
}
