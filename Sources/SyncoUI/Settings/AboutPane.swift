import SwiftUI

@MainActor
struct AboutPane: View {
    var body: some View {
        Form {
            Section {
                VStack(spacing: Theme.Spacing.row) {
                    Image(nsImage: NSApp.applicationIconImage)
                        .resizable()
                        .frame(width: Theme.Size.appIcon, height: Theme.Size.appIcon)
                    Text("Synco")
                        .font(.title.weight(.semibold))
                    Text("Version \(AppVersion.string)")
                        .foregroundStyle(.secondary)
                    Text("One clipboard for this Mac and your Android phone.")
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, Theme.Spacing.medium)
            }
            Section("Privacy") {
                InfoRow(
                    symbolName: "network",
                    title: "Stays on your network",
                    detail: "Your devices talk to each other directly. There is no server, no cloud and no account."
                )
                InfoRow(
                    symbolName: "lock.shield",
                    title: "Encrypted",
                    detail: "Everything that moves between your devices is encrypted end to end."
                )
                InfoRow(
                    symbolName: "person.badge.key.fill",
                    title: "Only devices you pair",
                    detail: "You compare a fingerprint once for each device, so nobody else on the network can pair with you."
                )
            }
            Section {
                LabeledContent("Made by") {
                    Link(AppLinks.authorName, destination: AppLinks.author)
                }
                Text("Synco is open source under the MIT License with attribution.")
                    .foregroundStyle(.secondary)
            }
        }
        .formStyle(.grouped)
    }
}
