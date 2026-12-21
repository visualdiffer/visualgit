//
//  RepositoryChooserWindowController+History.swift
//  VisualGit
//
//  Created by davide ficano on 20/12/26.
//  Copyright (c) 2026 visualdiffer.com
//

import AppKit

private extension NSUserInterfaceItemIdentifier {
    static let historyColumn = Self("history")
}

// MARK: - Table creation

extension RepositoryChooserWindowController {
    func createTableView() -> TableViewCommon {
        let view = TableViewCommon(frame: .zero)
        view.headerView = nil
        view.rowHeight = Self.rowHeight
        view.usesAlternatingRowBackgroundColors = true
        view.allowsMultipleSelection = true
        view.allowsExpansionToolTips = true
        view.columnAutoresizingStyle = .lastColumnOnlyAutoresizingStyle
        view.dataSource = self
        view.delegate = self
        view.target = self
        view.doubleAction = #selector(openClickedEntry)
        view.menu = createContextMenu()
        // a folder dropped on the history is opened
        view.registerForDraggedTypes([.fileURL])

        let column = NSTableColumn(identifier: .historyColumn)
        column.title = String(localized: "History")
        column.resizingMask = .autoresizingMask
        view.addTableColumn(column)

        return view
    }

    private func createContextMenu() -> NSMenu {
        let menu = NSMenu(title: String(localized: "History"))

        menu.addItem(
            withTitle: String(localized: "Select Invalid Paths"),
            action: #selector(selectInvalidPaths),
            keyEquivalent: ""
        ).target = self
        menu.addItem(.separator())
        menu.addItem(
            withTitle: String(localized: "Remove Selected Items"),
            action: #selector(removeSelectedEntries),
            keyEquivalent: ""
        ).target = self
        menu.addItem(
            withTitle: String(localized: "Remove Visible Items"),
            action: #selector(removeVisibleEntries),
            keyEquivalent: ""
        ).target = self

        return menu
    }
}

// MARK: - Actions

extension RepositoryChooserWindowController: NSMenuItemValidation {
    func validateMenuItem(_ menuItem: NSMenuItem) -> Bool {
        switch menuItem.action {
        case #selector(removeSelectedEntries):
            !tableView.selectedRowIndexes.isEmpty
        case #selector(selectInvalidPaths),
             #selector(removeVisibleEntries):
            !entries.isEmpty
        default:
            true
        }
    }

    // the empty area below the rows reports -1 and opens nothing
    @objc
    func openClickedEntry(_: Any?) {
        openEntry(at: tableView.clickedRow)
    }

    // a path is invalid when it no longer holds a repository, it is checked with the access its bookmark grants
    @objc
    func selectInvalidPaths(_: Any?) {
        let invalidRows = IndexSet(entries.indices.filter { row in
            let url = entries[row].url
            let securedURL = SecureBookmark.shared.secure(fromBookmark: url, startSecured: true)
            defer {
                SecureBookmark.shared.stopAccessing(url: securedURL)
            }

            return !GitRepository.isRepository(url)
        })

        tableView.selectRowIndexes(invalidRows, byExtendingSelection: false)
        window?.makeFirstResponder(tableView)
    }

    @objc
    func removeSelectedEntries(_: Any?) {
        removeEntries(at: tableView.selectedRowIndexes)
    }

    @objc
    func removeVisibleEntries(_: Any?) {
        let confirmed = NSAlert.showModalConfirm(
            messageText: String(localized: "Remove all visible history items?"),
            informativeText: String(localized: "Only the items currently shown will be removed. This can't be undone.")
        )

        if confirmed {
            removeEntries(at: IndexSet(entries.indices))
        }
    }

    private func removeEntries(at rows: IndexSet) {
        let paths = Set(rows.compactMap { entries.indices.contains($0) ? entries[$0].path : nil })
        guard !paths.isEmpty else {
            return
        }

        RepositoryHistory.shared.remove(paths: paths)
        reloadHistory()
    }
}

// MARK: - NSTableViewDataSource, NSTableViewDelegate

extension RepositoryChooserWindowController: NSTableViewDataSource, NSTableViewDelegate, TableViewCommonDelegate {
    func numberOfRows(in _: NSTableView) -> Int {
        entries.count
    }

    func tableView(_ tableView: NSTableView, viewFor tableColumn: NSTableColumn?, row: Int) -> NSView? {
        guard let identifier = tableColumn?.identifier else {
            return nil
        }

        let cell = tableView.makeView(withIdentifier: identifier, owner: nil) as? RepositoryHistoryCellView
            ?? RepositoryHistoryCellView(identifier: identifier)
        cell.update(entry: entries[row])
        cell.pattern = searchPattern

        return cell
    }

    func tableViewCommonKeyDown(_ tableView: NSTableView, event: NSEvent) -> Bool {
        if event.isDeleteShortcutKey(true) {
            removeEntries(at: tableView.selectedRowIndexes)
            return true
        }

        if event.isOpenKey {
            openEntry(at: tableView.selectedRow)
            return true
        }

        return false
    }

    func tableView(
        _ tableView: NSTableView,
        validateDrop info: any NSDraggingInfo,
        proposedRow _: Int,
        proposedDropOperation _: NSTableView.DropOperation
    ) -> NSDragOperation {
        guard droppedURL(info) != nil else {
            return []
        }

        tableView.setDropRow(-1, dropOperation: .on)
        return .copy
    }

    func tableView(
        _: NSTableView,
        acceptDrop info: any NSDraggingInfo,
        row _: Int,
        dropOperation _: NSTableView.DropOperation
    ) -> Bool {
        guard let url = droppedURL(info) else {
            return false
        }

        // the drop has not finished yet, an alert shown now would stop the drag animation
        DispatchQueue.main.async {
            RepositoryOpener.open(url)
        }
        return true
    }

    private func droppedURL(_ info: any NSDraggingInfo) -> URL? {
        let urls = info.draggingPasteboard.readObjects(forClasses: [NSURL.self]) as? [URL]

        return urls?.count == 1 ? urls?.first : nil
    }
}

// MARK: - NSSearchFieldDelegate

extension RepositoryChooserWindowController: NSSearchFieldDelegate {
    // the arrows move the history selection while the focus stays in the search field, Return opens it
    func control(_: NSControl, textView _: NSTextView, doCommandBy commandSelector: Selector) -> Bool {
        let row = tableView.selectedRow

        switch commandSelector {
        case #selector(NSResponder.insertNewline(_:)):
            openEntry(at: row)
            return true
        case #selector(NSResponder.moveUp(_:)):
            tableView.selectRow(closestTo: row - 1, byExtendingSelection: false, ensureVisible: true)
            return true
        case #selector(NSResponder.moveDown(_:)):
            tableView.selectRow(closestTo: row + 1, byExtendingSelection: false, ensureVisible: true)
            return true
        default:
            return false
        }
    }
}

private extension NSEvent {
    private static let returnKeyCode: UInt16 = 36
    private static let enterKeyCode: UInt16 = 76

    // Return or Enter without modifiers
    var isOpenKey: Bool {
        (keyCode == Self.returnKeyCode || keyCode == Self.enterKeyCode)
            && modifierFlags.isDisjoint(with: [.command, .option, .control, .shift])
    }
}
