import Foundation
import SyncoCore
import SyncoSettings
import SyncoSync

extension AppViewModel {
    var pairedDevices: [PairedDevice] {
        trustedPeers
            .compactMap { pairedDevice($0.deviceID) }
            .sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
    }

    func pairedDevice(_ deviceID: DeviceID) -> PairedDevice? {
        document.peer(deviceID).map { record in
            PairedDevice(
                record: record,
                peer: state.peer(deviceID),
                policy: document.directionPolicy(for: deviceID)
            )
        }
    }

    func title(of place: SettingsNavigation.Place) -> String {
        place.device.flatMap(pairedDevice)?.name ?? place.pane.title
    }
}
