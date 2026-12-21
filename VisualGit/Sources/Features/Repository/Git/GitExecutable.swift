//
//  GitExecutable.swift
//  VisualGit
//
//  Created by davide ficano on 20/12/26.
//  Copyright (c) 2026 visualdiffer.com
//

import AppKit

// /usr/bin/git is a shim that runs xcrun, which refuses to work inside the App Sandbox,
// so the real binary is searched where the developer tools install it
enum GitExecutable {
    private static let xcodeBundleIdentifier = "com.apple.dt.Xcode"
    private static let xcodeGitPath = "Contents/Developer/usr/bin/git"

    private static let fixedPaths = [
        "/Library/Developer/CommandLineTools/usr/bin/git",
        "/opt/homebrew/bin/git",
        "/usr/local/bin/git",
    ]

    static func find() -> URL? {
        var candidates = fixedPaths.map { URL(filePath: $0) }

        if let xcodeURL = NSWorkspace.shared.urlForApplication(withBundleIdentifier: xcodeBundleIdentifier) {
            candidates.insert(xcodeURL.appending(path: xcodeGitPath), at: 1)
        }

        return candidates.first { FileManager.default.isExecutableFile(atPath: $0.path(percentEncoded: false)) }
    }
}
