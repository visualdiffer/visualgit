//
//  RepositorySortOrder.swift
//  VisualGit
//
//  Created by davide ficano on 24/12/26.
//  Copyright (c) 2026 visualdiffer.com
//

import Foundation

// how the files are sorted inside each group of the changes list
struct RepositorySortOrder: Equatable {
    // the cases are in menu order, the raw values are stored in the preferences
    enum Key: String, CaseIterable {
        case folder
        case name
        case status

        var title: String {
            switch self {
            case .folder:
                String(localized: "Folder")
            case .name:
                String(localized: "Name")
            case .status:
                String(localized: "Status")
            }
        }
    }

    var key = Key.folder
    var isAscending = true

    // the direction applies only to the key, files with the same key are always listed by name and then by folder
    func sorted(_ changes: [GitChange]) -> [GitChange] {
        changes
            .map(SortableChange.init)
            .sorted { lhs, rhs in
                let result = lhs.compare(rhs, by: key)
                if result != .orderedSame {
                    return result == (isAscending ? .orderedAscending : .orderedDescending)
                }

                let nameResult = lhs.compare(rhs, by: .name)
                if nameResult != .orderedSame {
                    return nameResult == .orderedAscending
                }

                return lhs.compare(rhs, by: .folder) == .orderedAscending
            }
            .map(\.change)
    }
}

private extension RepositorySortOrder {
    // the parts of the path are extracted once and not at every comparison
    struct SortableChange {
        let change: GitChange
        let name: String
        let folders: [Substring]

        init(change: GitChange) {
            self.change = change
            name = change.fileName
            folders = change.path.split(separator: "/").dropLast()
        }

        func compare(_ other: Self, by key: RepositorySortOrder.Key) -> ComparisonResult {
            switch key {
            case .folder:
                compareFolders(other)
            case .name:
                name.localizedStandardCompare(other.name)
            case .status:
                Self.compare(change.kind.sortRank, other.change.kind.sortRank)
            }
        }

        // compared one folder at a time, so a folder comes right before its subfolders and the root comes first
        private func compareFolders(_ other: Self) -> ComparisonResult {
            for (folder, otherFolder) in zip(folders, other.folders) {
                let result = String(folder).localizedStandardCompare(String(otherFolder))
                if result != .orderedSame {
                    return result
                }
            }

            return Self.compare(folders.count, other.folders.count)
        }

        private static func compare(_ lhs: Int, _ rhs: Int) -> ComparisonResult {
            if lhs == rhs {
                return .orderedSame
            }

            return lhs < rhs ? .orderedAscending : .orderedDescending
        }
    }
}

private extension GitChange.Kind {
    var sortRank: Int {
        switch self {
        case .modified:
            0
        case .typeChanged:
            1
        case .added:
            2
        case .copied:
            3
        case .renamed:
            4
        case .deleted:
            5
        case .conflicted:
            6
        case .untracked:
            7
        }
    }
}
