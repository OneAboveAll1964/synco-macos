import SwiftUI

@MainActor
struct DeviceFactsSection: View {
    let device: PairedDevice

    var body: some View {
        Section("Details") {
            if let fingerprint = device.record.fingerprint {
                LabeledContent("Fingerprint") {
                    Text(fingerprint.grouped)
                        .monospaced()
                        .textSelection(.enabled)
                }
            }
            if let capabilities = device.peer?.peerCapabilities {
                LabeledContent("Accepts", value: CapabilityList.string(capabilities.accepts))
                LabeledContent("Sends", value: CapabilityList.string(capabilities.sends))
            }
            LabeledContent("Type", value: device.platform.displayName)
        }
    }
}
