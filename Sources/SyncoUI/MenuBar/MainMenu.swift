import AppKit

@MainActor
enum MainMenu {
    static func install(actions: AppActions) {
        let window = windowMenu()
        let main = NSMenu()
        main.items = [appMenu(actions), editMenu(), window].map { menu in
            let item = NSMenuItem()
            item.submenu = menu
            return item
        }
        NSApp.mainMenu = main
        NSApp.windowsMenu = window
    }

    private static func appMenu(_ actions: AppActions) -> NSMenu {
        let menu = NSMenu()
        menu.items = [
            MenuAction.item("About Synco", run: actions.showAbout),
            .separator(),
            MenuAction.item("Settings…", key: ",") { actions.openSettings(nil) },
            .separator(),
            item("Hide Synco", #selector(NSApplication.hide(_:)), key: "h"),
            item("Quit Synco", #selector(NSApplication.terminate(_:)), key: "q"),
        ]
        return menu
    }

    private static func editMenu() -> NSMenu {
        let menu = NSMenu(title: "Edit")
        menu.items = [
            item("Undo", Selector(("undo:")), key: "z"),
            item("Redo", Selector(("redo:")), key: "Z"),
            .separator(),
            item("Cut", #selector(NSText.cut(_:)), key: "x"),
            item("Copy", #selector(NSText.copy(_:)), key: "c"),
            item("Paste", #selector(NSText.paste(_:)), key: "v"),
            item("Select All", #selector(NSText.selectAll(_:)), key: "a"),
        ]
        return menu
    }

    private static func windowMenu() -> NSMenu {
        let menu = NSMenu(title: "Window")
        menu.items = [
            item("Minimize", #selector(NSWindow.performMiniaturize(_:)), key: "m"),
            item("Close", #selector(NSWindow.performClose(_:)), key: "w"),
        ]
        return menu
    }

    private static func item(_ title: String, _ action: Selector, key: String) -> NSMenuItem {
        NSMenuItem(title: title, action: action, keyEquivalent: key)
    }
}
