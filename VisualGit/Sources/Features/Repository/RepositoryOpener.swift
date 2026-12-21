//
//  RepositoryOpener.swift
//  VisualGit
//
//  Created by davide ficano on 20/12/26.
//  Copyright (c) 2026 visualdiffer.com
//

import AppKit

@MainActor
enum RepositoryOpener {
    // keeps the repository windows alive, they have no document owning them
    private static var windowControllers = [RepositoryWindowController]()
    // the security scopes started from a bookmark, released when their window closes
    private static var securedURLs = [ObjectIdentifier: URL]()

    // the launch dialog is the only way to pick a repository
    static func chooseRepository() {
        RepositoryChooserWindowController.shared.show()
    }

    // a folder picked from the history is reachable only through its bookmark once the app
    // has been relaunched, one chosen with the panel or dropped already carries the access
    @discardableResult
    static func open(_ url: URL) -> Bool {
        if let controller = windowControllers.first(where: { $0.repository.rootURL == url }) {
            didOpen(url)
            controller.showWindow(nil)
            return true
        }

        let securedURL = SecureBookmark.shared.secure(fromBookmark: url, startSecured: true)

        do {
            guard let executableURL = GitExecutable.find() else {
                throw GitError.executableNotFound
            }

            let repository = try GitRepository(rootURL: url, executableURL: executableURL)
            let controller = RepositoryWindowController(repository: repository)
            windowControllers.append(controller)
            if let securedURL {
                securedURLs[ObjectIdentifier(controller)] = securedURL
            }

            didOpen(url)
            controller.showWindow(nil)
            return true
        } catch {
            SecureBookmark.shared.stopAccessing(url: securedURL)
            NSAlert(error: error).runModal()
            return false
        }
    }

    static func didClose(_ controller: RepositoryWindowController) {
        windowControllers.removeAll { $0 === controller }
        SecureBookmark.shared.stopAccessing(url: securedURLs.removeValue(forKey: ObjectIdentifier(controller)))

        // as in VisualDiffer the dialog comes back when nothing is left open
        if windowControllers.isEmpty {
            chooseRepository()
        }
    }

    private static func didOpen(_ url: URL) {
        // the access is active here, so the bookmark can be created for the next launches
        SecureBookmark.shared.add(url)
        RepositoryHistory.shared.add(url)
        RepositoryChooserWindowController.shared.window?.orderOut(nil)
    }
}
