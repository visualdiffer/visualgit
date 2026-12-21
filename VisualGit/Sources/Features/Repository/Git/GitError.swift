//
//  GitError.swift
//  VisualGit
//
//  Created by davide ficano on 20/12/26.
//  Copyright (c) 2026 visualdiffer.com
//

import Foundation

enum GitError: Error, LocalizedError {
    case notRepository(URL)
    case executableNotFound
    case commandFailed(arguments: [String], status: Int32, message: String)

    var errorDescription: String? {
        switch self {
        case let .notRepository(url):
            String(localized: "The folder “\(url.lastPathComponent)” is not a git repository, it does not contain .git")
        case .executableNotFound:
            String(localized: "Unable to find git, install the Xcode Command Line Tools with “xcode-select --install”")
        case let .commandFailed(arguments, status, message):
            String(localized: "git \(arguments.joined(separator: " ")) failed with status \(status)\n\(message)")
        }
    }
}
