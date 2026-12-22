import SyncoCore

extension CloseReason {
    var explanation: String {
        switch self {
        case .versionMismatch: return "One of the two devices needs a newer Synco."
        case .unknownKey, .didMismatch, .badHandshake, .badAuth:
            return "The pairing no longer matches. Forget this device and pair it again."
        case .unpaired: return "The other device forgot this Mac. Pair it again."
        case .timeout: return "It stopped answering."
        default: return "The connection was closed."
        }
    }
}
