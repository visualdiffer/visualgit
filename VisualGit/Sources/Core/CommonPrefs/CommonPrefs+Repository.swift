//
//  CommonPrefs+Repository.swift
//  VisualGit
//
//  Created by davide ficano on 21/12/26.
//  Copyright (c) 2026 visualdiffer.com
//

import AppKit

enum RepositoryColorAttribute: String {
    case modified
    case added
    case deleted
    case renamed
    case untracked
    case conflicted
    case filePath

    // the system color used when the scheme has no entry, a custom VisualDiffer config has none
    var fallbackColor: NSColor {
        switch self {
        case .modified,
             .renamed:
            .systemBlue
        case .added:
            .systemGreen
        case .deleted:
            .systemRed
        case .untracked:
            .systemBrown
        case .conflicted:
            .systemOrange
        case .filePath:
            .secondaryLabelColor
        }
    }
}

extension CommonPrefs.Name {
    static let repositoryColorsMap = CommonPrefs.Name(rawValue: "repositoryColorsMap")
}

extension CommonPrefs {
    func repositoryColor(_ name: RepositoryColorAttribute) -> NSColor {
        guard let scheme = colorSchemeMap[CommonPrefs.Name.repositoryColorsMap.rawValue],
              let colorSet = scheme[name.rawValue] else {
            return name.fallbackColor
        }

        return colorSet.text
    }
}
