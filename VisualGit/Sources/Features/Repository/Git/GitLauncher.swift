//
//  GitLauncher.swift
//  VisualGit
//
//  Created by davide ficano on 23/12/26.
//  Copyright (c) 2026 visualdiffer.com
//

import Foundation
import Synchronization

// how git is started: the executable runs inside the App Sandbox, the user script outside of it,
// so a script can use any git, such as the Homebrew one
enum GitLauncher: Equatable {
    case executable(URL)
    case script(URL)

    var url: URL {
        switch self {
        case let .executable(url),
             let .script(url):
            url
        }
    }

    // blocking, returns the standard output
    func run(_ arguments: [String]) throws -> Data {
        switch self {
        case let .executable(url):
            try runExecutable(url, arguments: arguments)
        case let .script(url):
            try runScript(url, arguments: arguments)
        }
    }

    // the text printed by git, for example "git version 2.50.1 (Apple Git-155)"
    // running it is the only way to know if it is git and if the sandbox allows it
    @concurrent
    func version() async throws -> String {
        let message = try String(bytes: run(["--version"]), encoding: .utf8) ?? ""

        guard message.hasPrefix("git version") else {
            throw GitError.invalidExecutable(url, message: message)
        }

        return message.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private func runExecutable(_ url: URL, arguments: [String]) throws -> Data {
        let process = Process()
        process.executableURL = url
        process.arguments = arguments

        var environment = ProcessInfo.processInfo.environment
        environment["GIT_TERMINAL_PROMPT"] = "0"
        process.environment = environment

        let output = Pipe()
        let errors = Pipe()
        process.standardInput = FileHandle.nullDevice
        process.standardOutput = output
        process.standardError = errors

        do {
            try process.run()
        } catch {
            // the system reports a file the sandbox does not allow to run as not existing
            throw GitError.executableNotAllowed(url)
        }

        // stdout is drained before waiting, otherwise a full pipe blocks git forever
        let data = output.fileHandleForReading.readDataToEndOfFile()
        let errorData = errors.fileHandleForReading.readDataToEndOfFile()
        process.waitUntilExit()

        guard process.terminationStatus == 0 else {
            throw GitError.commandFailed(
                arguments: arguments,
                status: process.terminationStatus,
                message: String(bytes: errorData, encoding: .utf8) ?? ""
            )
        }

        return data
    }

    private func runScript(_ url: URL, arguments: [String]) throws -> Data {
        guard FileManager.default.isExecutableByOwner(url) else {
            throw OpenEditorError.missingExecutePermission(url)
        }

        let task = try NSUserUnixTask(url: url)
        let output = Pipe()
        let errors = Pipe()
        task.standardOutput = output.fileHandleForWriting
        task.standardError = errors.fileHandleForWriting

        let failure = Mutex<(any Error)?>(nil)

        // unlike Process the task leaves the writing ends open, closing them when the script ends
        // is what unblocks the reads below, so the error is always set before they return
        task.execute(withArguments: arguments) { error in
            failure.withLock { $0 = error }
            try? output.fileHandleForWriting.close()
            try? errors.fileHandleForWriting.close()
        }

        let data = output.fileHandleForReading.readDataToEndOfFile()
        let errorData = errors.fileHandleForReading.readDataToEndOfFile()

        let message = String(bytes: errorData, encoding: .utf8) ?? ""

        if let error = failure.withLock({ $0 }) {
            throw GitError.scriptFailed(url, message: message.isEmpty ? error.localizedDescription : message)
        }

        // with stderr redirected the task does not report a failed script, without this check
        // a failed git would be shown as a repository without changes
        if data.isEmpty, !message.isEmpty {
            throw GitError.scriptFailed(url, message: message)
        }

        return data
    }
}

private extension FileManager {
    func isExecutableByOwner(_ url: URL) -> Bool {
        // the sandbox denies the direct execution of a script, so isExecutableFile is not reliable
        guard let attributes = try? attributesOfItem(atPath: url.osPath),
              let permissions = attributes[.posixPermissions] as? Int else {
            return true
        }

        return (permissions & 0o100) != 0
    }
}
