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
    case customExecutableNotFound(URL)
    case executableNotAllowed(URL)
    case invalidExecutable(URL, message: String)
    case scriptFailed(URL, message: String)
    case commandFailed(arguments: [String], status: Int32, message: String)

    var errorDescription: String? {
        switch self {
        case let .notRepository(url):
            String(localized: "The folder “\(url.lastPathComponent)” is not a git repository, it does not contain .git")
        case .executableNotFound:
            String(localized: "Unable to find git, install the Xcode Command Line Tools with “xcode-select --install”")
        case let .customExecutableNotFound(url):
            String(localized: "Unable to run git at “\(url.osPath)”, choose another executable or add a script in the settings")
        case let .executableNotAllowed(url):
            String(localized: "The sandbox does not allow running “\(url.osPath)”, choose a script that runs it from the script folder")
        case let .invalidExecutable(url, message):
            String(localized: "“\(url.osPath)” cannot be used as git executable\n\(message)")
        case let .scriptFailed(url, message):
            String(localized: "The script “\(url.osPath)” failed\n\(message)")
        case let .commandFailed(arguments, status, message):
            String(localized: "git \(arguments.joined(separator: " ")) failed with status \(status)\n\(message)")
        }
    }
}
