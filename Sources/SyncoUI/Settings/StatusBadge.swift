import SwiftUI

@MainActor
struct StatusBadge: View {
    let text: String
    let color: Color

    var body: some View {
        Text(text)
            .font(Theme.Typography.badge)
            .foregroundStyle(color)
            .padding(.horizontal, Theme.Spacing.badge)
            .padding(.vertical, Theme.Spacing.line)
            .background(color.opacity(Theme.Palette.badgeFillOpacity), in: Capsule())
    }
}
