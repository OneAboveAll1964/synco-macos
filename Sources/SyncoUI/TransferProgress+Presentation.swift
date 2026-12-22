import Foundation

import SyncoTransfer

extension TransferProgress {
    var percentage: String {
        fraction.formatted(.percent.precision(.fractionLength(0)))
    }
}

extension TransferProgress.Direction {
    var symbolName: String {
        switch self {
        case .incoming: return "arrow.down.circle.fill"
        case .outgoing: return "arrow.up.circle.fill"
        }
    }
}
