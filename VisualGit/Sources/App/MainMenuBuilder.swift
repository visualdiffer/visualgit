//
//  MainMenuBuilder.swift
//  VisualGit
//
//  Created by davide ficano on 20/12/26.
//  Copyright (c) 2026 visualdiffer.com
//

import AppKit

// the main menu is built in code, every window that becomes main installs its own Edit, Actions
// and View submenus, these are the standard ones
@MainActor
enum MainMenuBuilder {
    // NSUpArrowFunctionKey and NSDownArrowFunctionKey, the same equivalents VisualDiffer uses
    private static let upArrowKey = "\u{F700}"
    private static let downArrowKey = "\u{F701}"

    @MainActor
    private enum StandardMenus {
        static let edit = editMenu()
        static let actions = NSMenu(title: String(localized: "Actions"))
        static let view = viewMenu()
    }

    static func build() -> NSMenu {
        let mainMenu = NSMenu(title: "MainMenu")

        add(applicationMenu(), to: mainMenu, tag: .application)
        add(fileMenu(), to: mainMenu, tag: .file)
        add(StandardMenus.edit, to: mainMenu, tag: .edit)
        add(navigateMenu(), to: mainMenu, tag: .navigate)
        add(StandardMenus.actions, to: mainMenu, tag: .actions)
        add(StandardMenus.view, to: mainMenu, tag: .view)

        let windowMenu = windowMenu()
        add(windowMenu, to: mainMenu, tag: .window)
        NSApp.windowsMenu = windowMenu

        return mainMenu
    }

    // installed by the windows that use the standard menus, as FilesWindowController.switchMenu installs its own
    static func switchToStandardMenus() {
        guard let mainMenu = NSApp.mainMenu else {
            return
        }

        mainMenu.item(withTag: MainMenu.edit.rawValue)?.submenu = StandardMenus.edit
        mainMenu.item(withTag: MainMenu.actions.rawValue)?.submenu = StandardMenus.actions
        mainMenu.item(withTag: MainMenu.view.rawValue)?.submenu = StandardMenus.view
    }

    private static func add(_ submenu: NSMenu, to mainMenu: NSMenu, tag: MainMenu) {
        let item = NSMenuItem(title: submenu.title, action: nil, keyEquivalent: "")
        item.tag = tag.rawValue
        item.submenu = submenu
        mainMenu.addItem(item)
    }

    private static func applicationMenu() -> NSMenu {
        let appName = ProcessInfo.processInfo.processName
        let menu = NSMenu(title: appName)

        menu.addItem(
            withTitle: String(localized: "About \(appName)"),
            action: #selector(NSApplication.orderFrontStandardAboutPanel(_:)),
            keyEquivalent: ""
        )
        menu.addItem(.separator())
        menu.addItem(
            withTitle: String(localized: "Settings…"),
            action: #selector(AppDelegate.showPreferences(_:)),
            keyEquivalent: ","
        )
        menu.addItem(.separator())

        let servicesItem = NSMenuItem(title: String(localized: "Services"), action: nil, keyEquivalent: "")
        let servicesMenu = NSMenu(title: String(localized: "Services"))
        servicesItem.submenu = servicesMenu
        NSApp.servicesMenu = servicesMenu
        menu.addItem(servicesItem)
        menu.addItem(.separator())

        menu.addItem(
            withTitle: String(localized: "Hide \(appName)"),
            action: #selector(NSApplication.hide(_:)),
            keyEquivalent: "h"
        )
        let hideOthers = menu.addItem(
            withTitle: String(localized: "Hide Others"),
            action: #selector(NSApplication.hideOtherApplications(_:)),
            keyEquivalent: "h"
        )
        hideOthers.keyEquivalentModifierMask = [.option, .command]
        menu.addItem(
            withTitle: String(localized: "Show All"),
            action: #selector(NSApplication.unhideAllApplications(_:)),
            keyEquivalent: ""
        )
        menu.addItem(.separator())
        menu.addItem(
            withTitle: String(localized: "Quit \(appName)"),
            action: #selector(NSApplication.terminate(_:)),
            keyEquivalent: "q"
        )

        return menu
    }

    private static func fileMenu() -> NSMenu {
        let menu = NSMenu(title: String(localized: "File"))

        menu.addItem(
            withTitle: String(localized: "Open Repository…"),
            action: #selector(NSDocumentController.openDocument(_:)),
            keyEquivalent: "o"
        )
        menu.addItem(
            withTitle: String(localized: "Refresh Changes"),
            action: #selector(RepositoryWindowController.refreshChanges(_:)),
            keyEquivalent: ""
        )
        menu.addItem(.separator())
        menu.addItem(
            withTitle: String(localized: "Close"),
            action: #selector(NSWindow.performClose(_:)),
            keyEquivalent: "w"
        )
        if AppFeatures.isSavingEnabled {
            let saveLeft = menu.addItem(
                withTitle: String(localized: "Save Left File"),
                action: #selector(FilesWindowController.saveLeftFile(_:)),
                keyEquivalent: "l"
            )
            saveLeft.keyEquivalentModifierMask = [.control, .command]
            let saveRight = menu.addItem(
                withTitle: String(localized: "Save Right File"),
                action: #selector(FilesWindowController.saveRightFile(_:)),
                keyEquivalent: "r"
            )
            saveRight.keyEquivalentModifierMask = [.control, .command]
        }
        menu.addItem(.separator())
        let sessionPreferences = menu.addItem(
            withTitle: String(localized: "Session Preferences…"),
            action: #selector(FilesWindowController.openSessionSettingsSheet(_:)),
            keyEquivalent: ","
        )
        sessionPreferences.keyEquivalentModifierMask = [.shift, .command]

        return menu
    }

    private static func editMenu() -> NSMenu {
        let menu = NSMenu(title: String(localized: "Edit"))

        menu.addItem(withTitle: String(localized: "Cut"), action: #selector(NSText.cut(_:)), keyEquivalent: "x")
        menu.addItem(withTitle: String(localized: "Copy"), action: #selector(NSText.copy(_:)), keyEquivalent: "c")
        menu.addItem(withTitle: String(localized: "Paste"), action: #selector(NSText.paste(_:)), keyEquivalent: "v")
        menu.addItem(.separator())
        menu.addItem(
            withTitle: String(localized: "Select All"),
            action: #selector(NSText.selectAll(_:)),
            keyEquivalent: "a"
        )
        menu.addItem(.separator())

        // the comparison windows replace this menu with their own, it uses the same find action
        let findMenu = NSMenu(title: String(localized: "Find"))
        findMenu.addItem(
            withTitle: String(localized: "Find..."),
            action: #selector(RepositoryChooserWindowController.find(_:)),
            keyEquivalent: "f"
        )
        menu.addItem(withTitle: String(localized: "Find"), action: nil, keyEquivalent: "").submenu = findMenu

        return menu
    }

    private static func navigateMenu() -> NSMenu {
        let menu = NSMenu(title: String(localized: "Navigate"))

        menu.addItem(
            withTitle: String(localized: "Previous Difference"),
            action: #selector(FilesWindowController.previousDifference(_:)),
            keyEquivalent: upArrowKey
        )
        menu.addItem(
            withTitle: String(localized: "Next Difference"),
            action: #selector(FilesWindowController.nextDifference(_:)),
            keyEquivalent: downArrowKey
        )
        menu.addItem(.separator())
        let previousFileItem = menu.addItem(
            withTitle: String(localized: "Previous Difference Files"),
            action: #selector(FilesWindowController.previousDifferenceFiles(_:)),
            keyEquivalent: upArrowKey
        )
        previousFileItem.keyEquivalentModifierMask = [.option, .command]
        let nextFileItem = menu.addItem(
            withTitle: String(localized: "Next Difference Files"),
            action: #selector(FilesWindowController.nextDifferenceFiles(_:)),
            keyEquivalent: downArrowKey
        )
        nextFileItem.keyEquivalentModifierMask = [.option, .command]
        menu.addItem(.separator())
        menu.addItem(
            withTitle: String(localized: "Jump to Line"),
            action: #selector(FilesWindowController.jumpToLine(_:)),
            keyEquivalent: "l"
        )

        return menu
    }

    private static func viewMenu() -> NSMenu {
        let menu = NSMenu(title: String(localized: "View"))

        let toolbarItem = menu.addItem(
            withTitle: String(localized: "Show Toolbar"),
            action: #selector(NSWindow.toggleToolbarShown(_:)),
            keyEquivalent: "t"
        )
        toolbarItem.keyEquivalentModifierMask = [.option, .command]
        menu.addItem(
            withTitle: String(localized: "Customize Toolbar…"),
            action: #selector(NSWindow.runToolbarCustomizationPalette(_:)),
            keyEquivalent: ""
        )
        menu.addItem(.separator())

        // the same equivalents of the VisualDiffer folder view
        let expandAllItem = menu.addItem(
            withTitle: String(localized: "Expand All"),
            action: #selector(RepositoryWindowController.expandAllGroups(_:)),
            keyEquivalent: "+"
        )
        expandAllItem.keyEquivalentModifierMask = .control
        let collapseAllItem = menu.addItem(
            withTitle: String(localized: "Collapse All"),
            action: #selector(RepositoryWindowController.collapseAllGroups(_:)),
            keyEquivalent: "-"
        )
        collapseAllItem.keyEquivalentModifierMask = .control

        return menu
    }

    private static func windowMenu() -> NSMenu {
        let menu = NSMenu(title: String(localized: "Window"))

        menu.addItem(
            withTitle: String(localized: "Minimize"),
            action: #selector(NSWindow.performMiniaturize(_:)),
            keyEquivalent: "m"
        )
        menu.addItem(
            withTitle: String(localized: "Zoom"),
            action: #selector(NSWindow.performZoom(_:)),
            keyEquivalent: ""
        )
        menu.addItem(.separator())
        menu.addItem(
            withTitle: String(localized: "Bring All to Front"),
            action: #selector(NSApplication.arrangeInFront(_:)),
            keyEquivalent: ""
        )

        return menu
    }
}
