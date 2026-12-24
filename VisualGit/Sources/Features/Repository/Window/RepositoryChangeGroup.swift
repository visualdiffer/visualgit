//
//  RepositoryChangeGroup.swift
//  VisualGit
//
//  Created by davide ficano on 21/12/26.
//  Copyright (c) 2026 visualdiffer.com
//

import Foundation

// the outline view needs objects as items, a change is wrapped to have a stable identity
final class RepositoryChangeItem: NSObject {
    let change: GitChange

    init(change: GitChange) {
        self.change = change
    }
}

// a section of the changes list, as IntelliJ shows the local changes
final class RepositoryChangeGroup: NSObject {
    // the cases are in display order
    enum Kind: CaseIterable {
        case changes
        case conflicts
        case unversioned
    }

    let kind: Kind
    let items: [RepositoryChangeItem]

    var title: String {
        switch kind {
        case .changes:
            String(localized: "Changes")
        case .conflicts:
            String(localized: "Merge Conflicts")
        case .unversioned:
            String(localized: "Unversioned Files")
        }
    }

    var countDescription: String {
        items.count == 1 ? String(localized: "1 file") : String(localized: "\(items.count) files")
    }

    private init(kind: Kind, items: [RepositoryChangeItem]) {
        self.kind = kind
        self.items = items
    }

    // the groups in display order with their files sorted, a group without files is not shown
    static func groups(from changes: [GitChange], sortedBy order: RepositorySortOrder) -> [RepositoryChangeGroup] {
        let itemsByKind = Dictionary(grouping: order.sorted(changes).map(RepositoryChangeItem.init)) {
            $0.change.kind.groupKind
        }

        return Kind.allCases.compactMap { kind in
            guard let items = itemsByKind[kind], !items.isEmpty else {
                return nil
            }

            return RepositoryChangeGroup(kind: kind, items: items)
        }
    }
}

extension GitChange.Kind {
    var groupKind: RepositoryChangeGroup.Kind {
        switch self {
        case .modified,
             .added,
             .deleted,
             .renamed,
             .copied,
             .typeChanged:
            .changes
        case .conflicted:
            .conflicts
        case .untracked:
            .unversioned
        }
    }
}
