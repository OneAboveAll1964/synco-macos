import SyncoCore

@MainActor
struct AppActions {
    let sendText: @MainActor () -> Void
    let sendFiles: @MainActor () -> Void
    let pairByQR: @MainActor () -> Void
    let openSettings: @MainActor (SettingsPane?) -> Void
    let openDevice: @MainActor (DeviceID) -> Void
    let showAbout: @MainActor () -> Void
    let quit: @MainActor () -> Void
}
