import SwiftUI
import SyncoSync

@MainActor
public struct StatusPanel: View {
    let viewModel: AppViewModel
    let actions: StatusPanelActions

    public init(viewModel: AppViewModel, actions: StatusPanelActions) {
        self.viewModel = viewModel
        self.actions = actions
    }

    @State private var tab = StatusPanelTab.devices

    public var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.medium) {
            StatusPanelHeader(identity: viewModel.state.identity, summary: viewModel.summary)
            if let problem = viewModel.state.problem {
                ProblemBanner(problem: problem)
            }
            DirectionControl(selection: viewModel.directionChoice) { choice in
                viewModel.setDirectionChoice(choice)
            }
            ActionRow(actions: actions)
            Divider()
            HStack(spacing: Theme.Spacing.tight) {
                ForEach(StatusPanelTab.allCases) { entry in
                    StatusPanelTabButton(
                        title: entry.label(transferCount: viewModel.state.transfers.count),
                        isSelected: entry == tab
                    ) {
                        tab = entry
                    }
                }
            }
            StatusPanelTabContent(tab: tab, viewModel: viewModel)
            Divider()
            StatusPanelFooter(openSettings: actions.openSettings, quit: actions.quit)
        }
        .padding(Theme.Spacing.large)
        .frame(width: Theme.Size.popoverWidth)
    }
}
