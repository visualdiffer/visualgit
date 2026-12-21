//
//  GitChange+Display.swift
//  VisualGit
//
//  Created by davide ficano on 20/12/26.
//  Copyright (c) 2026 visualdiffer.com
//

import Foundation

extension GitChange.Kind {
    var title: String {
        switch self {
        case .modified:
            String(localized: "Modified")
        case .added:
            String(localized: "Added")
        case .deleted:
            String(localized: "Deleted")
        case .renamed:
            String(localized: "Renamed")
        case .copied:
            String(localized: "Copied")
        case .typeChanged:
            String(localized: "Type Changed")
        case .untracked:
            String(localized: "Untracked")
        case .conflicted:
            String(localized: "Conflicted")
        }
    }

    var colorAttribute: RepositoryColorAttribute {
        switch self {
        case .modified,
             .typeChanged:
            .modified
        case .added,
             .copied:
            .added
        case .deleted:
            .deleted
        case .renamed:
            .renamed
        case .untracked:
            .untracked
        case .conflicted:
            .conflicted
        }
    }
}

extension GitChange {
    var displayPath: String {
        if let originalPath, kind == .renamed || kind == .copied {
            return "\(originalPath) → \(path)"
        }
        return path
    }

    var fileName: String {
        (path as NSString).lastPathComponent
    }

    // the folder relative to the repository root, files in the root show the repository name,
    // a rename also shows where it comes from
    func displayFolder(repositoryName: String) -> String {
        let folder = (path as NSString).deletingLastPathComponent
        let displayed = folder.isEmpty ? repositoryName : folder
        if let originalPath, kind == .renamed || kind == .copied {
            return "\(displayed) ← \(originalPath)"
        }
        return displayed
    }
}
