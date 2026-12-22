import SwiftUI

enum SettingsPane: String, CaseIterable, Identifiable, Hashable {
    case general
    case devices
    case clips
    case transfers
    case stayAwake
    case android
    case about

    static let sidebarGroups: [[SettingsPane]] = [
        [.general, .devices],
        [.clips, .transfers],
        [.stayAwake, .android],
        [.about],
    ]

    var id: String { rawValue }

    var title: String {
        switch self {
        case .general: return "General"
        case .devices: return "Devices"
        case .clips: return "Recent Clips"
        case .transfers: return "Transfers"
        case .stayAwake: return "Stay Awake"
        case .android: return "Android Access"
        case .about: return "About"
        }
    }

    var symbolName: String {
        switch self {
        case .general: return "gearshape.fill"
        case .devices: return "smartphone"
        case .clips: return "doc.on.clipboard.fill"
        case .transfers: return "arrow.up.arrow.down"
        case .stayAwake: return "cup.and.saucer.fill"
        case .android: return "terminal.fill"
        case .about: return "info"
        }
    }

    var color: Color {
        switch self {
        case .general, .about: return .gray
        case .devices: return .blue
        case .clips: return .orange
        case .transfers: return .green
        case .stayAwake: return .indigo
        case .android: return .teal
        }
    }
}
