//
//  RepositoryWindowController+Outline.swift
//  VisualGit
//
//  Created by davide ficano on 21/12/26.
//  Copyright (c) 2026 visualdiffer.com
//

import AppKit

// MARK: - Selection

extension RepositoryWindowController {
    // the index in changes of the selected file, nil when nothing or a group is selected
    var selectedChangeIndex: Int? {
        guard let selected = outlineView.item(atRow: outlineView.selectedRow) as? RepositoryChangeItem else {
            return nil
        }

        return changeItems.firstIndex { $0 === selected }
    }

    // a file in a closed group is shown by opening the group
    func selectChange(at index: Int) {
        let item = changeItems[index]
        if let group = groups.first(where: { $0.items.contains { $0 === item } }) {
            outlineView.expandItem(group)
        }

        let row = outlineView.row(forItem: item)
        guard row >= 0 else {
            return
        }

        outlineView.selectRowIndexes(IndexSet(integer: row), byExtendingSelection: false)
        outlineView.scrollRowToVisible(row)
    }
}

// MARK: - NSOutlineViewDataSource, NSOutlineViewDelegate

extension RepositoryWindowController: NSOutlineViewDataSource, NSOutlineViewDelegate {
    func outlineView(_: NSOutlineView, numberOfChildrenOfItem item: Any?) -> Int {
        guard let item else {
            return groups.count
        }

        return (item as? RepositoryChangeGroup)?.items.count ?? 0
    }

    func outlineView(_: NSOutlineView, child index: Int, ofItem item: Any?) -> Any {
        if let group = item as? RepositoryChangeGroup {
            return group.items[index]
        }

        return groups[index]
    }

    func outlineView(_: NSOutlineView, isItemExpandable item: Any) -> Bool {
        item is RepositoryChangeGroup
    }

    func outlineView(_ outlineView: NSOutlineView, viewFor _: NSTableColumn?, item: Any) -> NSView? {
        if let group = item as? RepositoryChangeGroup {
            let cell = outlineView.makeView(withIdentifier: .groupCell, owner: self) as? RepositoryGroupCellView
                ?? RepositoryGroupCellView(identifier: .groupCell)
            cell.show(group)

            return cell
        }

        guard let changeItem = item as? RepositoryChangeItem else {
            return nil
        }

        let cell = outlineView.makeView(withIdentifier: .changeCell, owner: self) as? RepositoryChangeCellView
            ?? RepositoryChangeCellView(identifier: .changeCell)
        cell.show(changeItem.change, repositoryName: repository.name)

        return cell
    }

    func outlineViewItemDidExpand(_ notification: Notification) {
        if let group = notification.userInfo?["NSObject"] as? RepositoryChangeGroup {
            collapsedGroups.remove(group.kind)
        }
    }

    func outlineViewItemDidCollapse(_ notification: Notification) {
        if let group = notification.userInfo?["NSObject"] as? RepositoryChangeGroup {
            collapsedGroups.insert(group.kind)
        }
    }
}

private extension NSUserInterfaceItemIdentifier {
    static let groupCell = Self("groupCell")
    static let changeCell = Self("changeCell")
}
