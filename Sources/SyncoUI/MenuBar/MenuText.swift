import Foundation

enum MenuText {
    static let maxCharacters = 44

    static func shortened(_ text: String) -> String {
        guard text.count > maxCharacters else { return text }
        return text.prefix(maxCharacters - 1).trimmingCharacters(in: .whitespaces) + "…"
    }
}
