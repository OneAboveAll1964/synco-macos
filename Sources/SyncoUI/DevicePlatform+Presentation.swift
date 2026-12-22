import SyncoCore

extension DevicePlatform {
    var symbolName: String {
        switch self {
        case .macOS: return "laptopcomputer"
        case .android: return "smartphone"
        }
    }
}
