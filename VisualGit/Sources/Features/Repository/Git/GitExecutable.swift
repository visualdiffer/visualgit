//
//  GitExecutable.swift
//  VisualGit
//
//  Created by davide ficano on 20/12/26.
//  Copyright (c) 2026 visualdiffer.com
//

import AppKit

// /usr/bin/git is a shim that runs xcrun, which refuses to work inside the App Sandbox,
// so the real binary is searched where the developer tools install it.
// The sandbox does not allow running any other git, not even when it is chosen with the open panel,
// to run it the user chooses a script placed in the application scripts folder
@MainActor
enum GitExecutable {
    private static let xcodeBundleIdentifier = "com.apple.dt.Xcode"
    private static let xcodeGitPath = "Contents/Developer/usr/bin/git"

    private static let fixedPaths = [
        "/Library/Developer/CommandLineTools/usr/bin/git",
    ]

    // the executable or the script chosen in the settings, nil when git is detected automatically
    static var customURL: URL? {
        CommonPrefs.shared.string(forKey: .gitExecutablePath).map { URL(filePath: $0) }
    }

    static var scriptsFolderURL: URL? {
        try? FileManager.default.url(
            for: .applicationScriptsDirectory,
            in: .userDomainMask,
            appropriateFor: nil,
            create: false
        )
    }

    // a custom executable no longer available is an error, silently running
    // a different git would hide the problem
    static func resolve() throws -> GitLauncher {
        guard let customURL else {
            guard let url = find() else {
                throw GitError.executableNotFound
            }

            return .executable(url)
        }

        let launcher = launcher(for: customURL)

        // only the launcher can tell if a script is executable, the sandbox denies it here
        let isAvailable = switch launcher {
        case .executable:
            isExecutable(customURL)
        case .script:
            FileManager.default.fileExists(atPath: customURL.osPath)
        }

        guard isAvailable else {
            throw GitError.customExecutableNotFound(customURL)
        }

        return launcher
    }

    // only the scripts in the application scripts folder can run outside the sandbox
    static func launcher(for url: URL) -> GitLauncher {
        guard let folderURL = scriptsFolderURL else {
            return .executable(url)
        }

        let folderPath = folderURL.resolvingSymlinksInPath().osPath + "/"
        let isScript = url.resolvingSymlinksInPath().osPath.hasPrefix(folderPath)

        return isScript ? .script(url) : .executable(url)
    }

    static func setCustom(_ url: URL) {
        CommonPrefs.shared.set(url.osPath, forKey: .gitExecutablePath)
        NotificationCenter.default.post(name: .gitExecutableDidChange, object: nil)
    }

    static func removeCustom() {
        CommonPrefs.shared.removeObject(forKey: .gitExecutablePath)
        NotificationCenter.default.post(name: .gitExecutableDidChange, object: nil)
    }

    static func find() -> URL? {
        var candidates = fixedPaths.map { URL(filePath: $0) }

        if let xcodeURL = NSWorkspace.shared.urlForApplication(withBundleIdentifier: xcodeBundleIdentifier) {
            candidates.insert(xcodeURL.appending(path: xcodeGitPath), at: 1)
        }

        return candidates.first(where: isExecutable)
    }

    private static func isExecutable(_ url: URL) -> Bool {
        FileManager.default.isExecutableFile(atPath: url.osPath)
    }
}

extension Notification.Name {
    static let gitExecutableDidChange = Notification.Name("com.visualgit.notification.gitExecutableDidChange")
}

extension CommonPrefs.Name {
    static let gitExecutablePath = CommonPrefs.Name(rawValue: "gitExecutablePath")
}
