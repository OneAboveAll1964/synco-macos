import Observation
import SyncoCore

@MainActor
@Observable
final class SettingsNavigation {
    struct Place: Hashable {
        var pane: SettingsPane
        var device: DeviceID?
    }

    private(set) var place = Place(pane: .general)
    private var backStack: [Place] = []
    private var forwardStack: [Place] = []

    var selection: SettingsPane? {
        get { place.pane }
        set {
            guard let newValue, newValue != place.pane else { return }
            show(newValue)
        }
    }

    var devicePath: [DeviceID] {
        get { place.device.map { [$0] } ?? [] }
        set {
            guard place.pane == .devices else { return }
            go(to: Place(pane: .devices, device: newValue.last))
        }
    }

    var canGoBack: Bool { !backStack.isEmpty }
    var canGoForward: Bool { !forwardStack.isEmpty }

    func show(_ pane: SettingsPane) {
        go(to: Place(pane: pane))
    }

    func show(_ device: DeviceID) {
        show(.devices)
        go(to: Place(pane: .devices, device: device))
    }

    func goBack() {
        guard let previous = backStack.popLast() else { return }
        forwardStack.append(place)
        place = previous
    }

    func goForward() {
        guard let next = forwardStack.popLast() else { return }
        backStack.append(place)
        place = next
    }

    func clearHistory() {
        backStack.removeAll()
        forwardStack.removeAll()
    }

    private func go(to next: Place) {
        guard next != place else { return }
        backStack.append(place)
        forwardStack.removeAll()
        place = next
    }
}
