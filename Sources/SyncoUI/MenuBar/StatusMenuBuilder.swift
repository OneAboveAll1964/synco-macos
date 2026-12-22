import AppKit
import SyncoSync

@MainActor
struct StatusMenuBuilder {
    static let maxClips = 8

    let viewModel: AppViewModel
    let actions: AppActions

    func items() -> [NSMenuItem] {
        let groups = [status, devices, nearby, transfers, syncing, app, quit]
        return groups.filter { !$0.isEmpty }.reduce(into: []) { items, group in
            if !items.isEmpty { items.append(.separator()) }
            items.append(contentsOf: group)
        }
    }

    private var status: [NSMenuItem] {
        var items = [disabled(viewModel.summary.menuTitle)]
        if let problem = viewModel.state.problem {
            items.append(MenuAction.item(problem.title, symbolName: "exclamationmark.triangle.fill") {
                actions.openSettings(.general)
            })
        }
        items.append(MenuAction.item(
            "Send Text…",
            symbolName: "character.cursor.ibeam",
            run: actions.sendText
        ))
        items.append(MenuAction.item(
            "Send Files…",
            symbolName: "doc.badge.arrow.up",
            run: actions.sendFiles
        ))
        return items
    }

    private var syncing: [NSMenuItem] {
        let clips = NSMenuItem(title: "Recent Clips", action: nil, keyEquivalent: "")
        clips.image = symbol("doc.on.clipboard")
        clips.submenu = submenu(clipItems)
        let direction = NSMenuItem(title: "Sync Direction", action: nil, keyEquivalent: "")
        direction.image = symbol("arrow.left.arrow.right")
        direction.submenu = submenu(directionItems)
        let isPaused = viewModel.document.paused
        let pause = MenuAction.item(
            isPaused ? "Resume Syncing" : "Pause Syncing",
            symbolName: isPaused ? "play.fill" : "pause.fill"
        ) {
            viewModel.setPaused(!isPaused)
        }
        return [clips, direction, pause]
    }

    private var clipItems: [NSMenuItem] {
        guard !viewModel.clips.isEmpty else { return [disabled("Nothing Copied Yet")] }
        let recent = viewModel.clips.prefix(Self.maxClips).map { clip in
            let item = MenuAction.item(MenuText.shortened(clip.singleLine), symbolName: clip.symbolName) {
                ClipboardCopy.copy(clip.text)
            }
            item.toolTip = "Click to copy"
            return item
        }
        return recent + [.separator(), MenuAction.item("Show All Clips…") { actions.openSettings(.clips) }]
    }

    private var directionItems: [NSMenuItem] {
        DirectionChoice.directions.map { choice in
            let item = MenuAction.item(choice.menuTitle, symbolName: choice.symbolName) {
                viewModel.setDirectionChoice(choice)
            }
            item.state = choice == viewModel.directionChoice ? .on : .off
            item.toolTip = choice.detail
            return item
        }
    }

    private var app: [NSMenuItem] {
        [
            MenuAction.item("Settings…", symbolName: "gearshape", key: ",") { actions.openSettings(nil) },
            MenuAction.item("About Synco", symbolName: "info.circle", run: actions.showAbout),
        ]
    }

    private var quit: [NSMenuItem] {
        [MenuAction.item("Quit Synco", key: "q", run: actions.quit)]
    }
}
