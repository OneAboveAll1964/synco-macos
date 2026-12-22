import SwiftUI

@MainActor
struct SettingsIcon: View {
    let symbolName: String
    let color: Color
    var size = Theme.Size.sidebarIcon

    private static let symbolScale: CGFloat = 0.55
    private static let cornerScale: CGFloat = 0.26

    var body: some View {
        Image(systemName: symbolName)
            .font(.system(size: size * Self.symbolScale, weight: .semibold))
            .foregroundStyle(.white)
            .frame(width: size, height: size)
            .background(
                color.gradient,
                in: RoundedRectangle(cornerRadius: size * Self.cornerScale, style: .continuous)
            )
    }
}
