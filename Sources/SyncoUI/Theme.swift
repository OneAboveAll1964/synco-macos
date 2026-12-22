import SwiftUI

enum Theme {
    enum Spacing {
        static let line: CGFloat = 2
        static let tight: CGFloat = 4
        static let badge: CGFloat = 7
        static let small: CGFloat = 8
        static let row: CGFloat = 10
        static let medium: CGFloat = 14
        static let dialog: CGFloat = 16
        static let empty: CGFloat = 24
    }

    enum Size {
        static let settingsWindow = CGSize(width: 760, height: 560)
        static let settingsWindowMinimum = CGSize(width: 700, height: 480)
        static let sidebarMinimum: CGFloat = 190
        static let sidebarIdeal: CGFloat = 210
        static let sidebarMaximum: CGFloat = 260
        static let sidebarIcon: CGFloat = 20
        static let menuIcon: CGFloat = 16
        static let rowIcon: CGFloat = 30
        static let detailIcon: CGFloat = 54
        static let appIcon: CGFloat = 96
        static let statusSymbol: CGFloat = 30
        static let statusSymbolWidth: CGFloat = 44
        static let infoSymbol: CGFloat = 17
        static let infoSymbolWidth: CGFloat = 24
        static let dialogWidth: CGFloat = 400
        static let textEditorHeight: CGFloat = 130
        static let qrCode: CGFloat = 240
    }

    enum Radius {
        static let field: CGFloat = 8
        static let code: CGFloat = 14
    }

    enum Palette {
        static let online = Color.green
        static let engaged = Color.orange
        static let paused = Color.yellow
        static let failure = Color.red
        static let offline = Color.secondary
        static let device = Color.blue
        static let badgeFillOpacity = 0.14
    }

    enum Typography {
        static let fingerprint = Font.system(size: 19, weight: .semibold, design: .monospaced)
        static let detailTitle = Font.title3.weight(.semibold)
        static let badge = Font.caption.weight(.medium)
    }
}
