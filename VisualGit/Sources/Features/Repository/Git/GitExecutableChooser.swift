//
//  GitExecutableChooser.swift
//  VisualGit
//
//  Created by davide ficano on 23/12/26.
//  Copyright (c) 2026 visualdiffer.com
//

import AppKit

@MainActor
enum GitExecutableChooser {
    // asks for an executable only when there is none to use
    static func chooseIfMissing() async {
        do {
            _ = try GitExecutable.resolve()
        } catch {
            let alert = NSAlert(error: error)
            alert.addButton(withTitle: NSLocalizedString("Choose...", comment: ""))
            alert.addButton(withTitle: NSLocalizedString("Cancel", comment: ""))

            if alert.runModal() == .alertFirstButtonReturn {
                await choose()
            }
        }
    }

    static func choose() async {
        guard let url = selectExecutable() else {
            return
        }

        do {
            // only an executable that answers as git is accepted
            _ = try await GitExecutable.launcher(for: url).version()
            GitExecutable.setCustom(url)
        } catch {
            NSAlert(error: error).runModal()
        }
    }

    private static func selectExecutable() -> URL? {
        let openPanel = NSOpenPanel()
        openPanel.title = NSLocalizedString("Select Git Executable", comment: "")
        // since 10.11 the title is no longer shown so we use the message property
        openPanel.message = openPanel.title
        openPanel.canChooseFiles = true
        openPanel.canChooseDirectories = false
        openPanel.allowsMultipleSelection = false
        // the folders containing git, such as /opt, are hidden
        openPanel.showsHiddenFiles = true
        // keep the Homebrew link, the file it points to changes at every update
        openPanel.resolvesAliases = false
        // the Apple git is found automatically, so usually a script is what the user looks for
        openPanel.directoryURL = GitExecutable.customURL?.deletingLastPathComponent() ?? GitExecutable.scriptsFolderURL

        return openPanel.runModal() == .OK ? openPanel.url : nil
    }
}
