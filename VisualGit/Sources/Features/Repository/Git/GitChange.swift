//
//  GitChange.swift
//  VisualGit
//
//  Created by davide ficano on 20/12/26.
//  Copyright (c) 2026 visualdiffer.com
//

import Foundation

// a file that differs between HEAD and the working tree, as reported by `git status`
struct GitChange: Sendable, Hashable {
    enum Kind: Sendable {
        case modified
        case added
        case deleted
        case renamed
        case copied
        case typeChanged
        case untracked
        case conflicted
    }

    let kind: Kind
    // relative to the repository root, the working tree side
    let path: String
    // the HEAD side of a rename or a copy
    let originalPath: String?

    // the path of the HEAD version, nil when the file does not exist in HEAD
    var headPath: String? {
        switch kind {
        case .added,
             .untracked:
            nil
        default:
            originalPath ?? path
        }
    }

    var hasWorkingFile: Bool {
        kind != .deleted
    }
}
