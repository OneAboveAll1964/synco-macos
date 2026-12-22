import Foundation

import SyncoSync

extension ClipHistoryEntry {
    var symbolName: String {
        isURL ? "link" : "text.alignleft"
    }

    var origin: String {
        fromPeer ? "From your phone" : "From this Mac"
    }

    var singleLine: String {
        text.split(whereSeparator: \.isNewline)
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }
            .joined(separator: " ")
    }
}
