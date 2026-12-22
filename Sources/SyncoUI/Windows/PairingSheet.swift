import SwiftUI
import SyncoSync

@MainActor
public struct PairingSheet: View {
    let request: PairingRequestSnapshot
    let onApprove: () -> Void
    let onReject: () -> Void

    public init(
        request: PairingRequestSnapshot,
        onApprove: @escaping () -> Void,
        onReject: @escaping () -> Void
    ) {
        self.request = request
        self.onApprove = onApprove
        self.onReject = onReject
    }

    public var body: some View {
        DialogLayout(
            title: "Pair with \(request.displayName)?",
            message: "Check that these four groups match exactly what \(request.displayName) is showing."
        ) {
            DeviceIcon(platform: request.platform, size: Theme.Size.detailIcon)
        } content: {
            FingerprintDisplay(fingerprint: request.fingerprint)
            Text("If they differ, don't pair: something else is answering on this network.")
                .font(.caption)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
        } buttons: {
            Button("Don't Pair", role: .cancel, action: onReject)
                .keyboardShortcut(.cancelAction)
            Spacer()
            Button("Pair", action: onApprove)
                .keyboardShortcut(.defaultAction)
        }
    }
}
