//
//  RepositoryWindowController+Sort.swift
//  VisualGit
//
//  Created by davide ficano on 24/12/26.
//  Copyright (c) 2026 visualdiffer.com
//

import AppKit

// MARK: - Sort menu

extension RepositoryWindowController {
    @objc
    func showSortMenu(_ sender: NSButton) {
        let bottomLeft = NSPoint(x: 0, y: sender.isFlipped ? sender.bounds.maxY : sender.bounds.minY)

        createSortMenu().popUp(positioning: nil, at: bottomLeft, in: sender)
    }

    // the menu is created every time it opens, the order may have been changed from another window
    private func createSortMenu() -> NSMenu {
        let order = CommonPrefs.shared.repositorySortOrder
        let menu = NSMenu()

        menu.addItem(.sectionHeader(title: String(localized: "Sort By")))
        for key in RepositorySortOrder.Key.allCases {
            let item = menu.addItem(withTitle: key.title, action: #selector(changeSortKey), keyEquivalent: "")
            item.target = self
            item.representedObject = key.rawValue
            item.state = key == order.key ? .on : .off
        }

        menu.addItem(.separator())
        for (title, isAscending) in [
            (String(localized: "Ascending"), true),
            (String(localized: "Descending"), false),
        ] {
            let item = menu.addItem(withTitle: title, action: #selector(changeSortDirection), keyEquivalent: "")
            item.target = self
            item.representedObject = isAscending
            item.state = isAscending == order.isAscending ? .on : .off
        }

        return menu
    }

    @objc
    private func changeSortKey(_ sender: NSMenuItem) {
        guard let rawValue = sender.representedObject as? String,
              let key = RepositorySortOrder.Key(rawValue: rawValue) else {
            return
        }

        CommonPrefs.shared.repositorySortOrder.key = key
        sortChanges()
    }

    @objc
    private func changeSortDirection(_ sender: NSMenuItem) {
        guard let isAscending = sender.representedObject as? Bool else {
            return
        }

        CommonPrefs.shared.repositorySortOrder.isAscending = isAscending
        sortChanges()
    }
}
