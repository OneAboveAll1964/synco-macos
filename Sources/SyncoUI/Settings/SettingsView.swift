import SwiftUI

@MainActor
struct SettingsView: View {
    let viewModel: AppViewModel
    let actions: AppActions
    @Bindable var navigation: SettingsNavigation

    var body: some View {
        NavigationSplitView {
            sidebar
        } detail: {
            detail(for: navigation.place.pane)
                .navigationTitle(navigation.place.pane.title)
                .id(navigation.place.pane)
        }
        .toolbar {
            ToolbarItemGroup(placement: .navigation) {
                Button(action: navigation.goBack) {
                    Label("Back", systemImage: "chevron.left")
                }
                .help("Back")
                .keyboardShortcut("[", modifiers: .command)
                .disabled(!navigation.canGoBack)
                Button(action: navigation.goForward) {
                    Label("Forward", systemImage: "chevron.right")
                }
                .help("Forward")
                .keyboardShortcut("]", modifiers: .command)
                .disabled(!navigation.canGoForward)
            }
        }
        .frame(
            minWidth: Theme.Size.settingsWindowMinimum.width,
            minHeight: Theme.Size.settingsWindowMinimum.height
        )
    }

    private var sidebar: some View {
        List(selection: $navigation.selection) {
            ForEach(SettingsPane.sidebarGroups, id: \.self) { group in
                Section {
                    ForEach(group) { pane in
                        Label {
                            Text(pane.title)
                        } icon: {
                            SettingsIcon(symbolName: pane.symbolName, color: pane.color)
                        }
                        .tag(pane)
                    }
                }
            }
        }
        .listStyle(.sidebar)
        .navigationSplitViewColumnWidth(
            min: Theme.Size.sidebarMinimum,
            ideal: Theme.Size.sidebarIdeal,
            max: Theme.Size.sidebarMaximum
        )
    }

    @ViewBuilder
    private func detail(for pane: SettingsPane) -> some View {
        switch pane {
        case .general: GeneralPane(viewModel: viewModel)
        case .devices: DevicesPane(viewModel: viewModel, actions: actions, navigation: navigation)
        case .clips: ClipsPane(viewModel: viewModel, actions: actions)
        case .transfers: TransfersPane(viewModel: viewModel, actions: actions)
        case .stayAwake: StayAwakePane(viewModel: viewModel)
        case .android: AndroidAccessPane(viewModel: viewModel)
        case .about: AboutPane()
        }
    }
}
