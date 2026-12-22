import SwiftUI
import SyncoSync

@MainActor
struct QRPairingSheet: View {
    let code: QRPairingCode
    let onDone: () -> Void

    var body: some View {
        DialogLayout(
            title: "Pair with a QR Code",
            message: "On your phone, open Synco, go to Service and tap the scan button. Then point the camera here."
        ) {
            if let image = QRCodeImage.render(code.payload) {
                Image(nsImage: image)
                    .interpolation(.none)
                    .resizable()
                    .frame(width: Theme.Size.qrCode, height: Theme.Size.qrCode)
                    .padding(Theme.Spacing.small)
                    .background(.white, in: RoundedRectangle(cornerRadius: Theme.Radius.code, style: .continuous))
                    .accessibilityLabel("QR pairing code")
            }
        } content: {
            Text("You can close this window. The code works for ten minutes, or until one phone uses it.")
                .font(.caption)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
        } buttons: {
            Spacer()
            Button("Done", action: onDone)
                .keyboardShortcut(.defaultAction)
        }
    }
}
