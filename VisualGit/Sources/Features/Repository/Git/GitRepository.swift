//
//  GitRepository.swift
//  VisualGit
//
//  Created by davide ficano on 20/12/26.
//  Copyright (c) 2026 visualdiffer.com
//

import Foundation

struct GitRepository: Sendable {
    let rootURL: URL
    let launcher: GitLauncher

    var name: String {
        rootURL.lastPathComponent
    }

    init(rootURL: URL, launcher: GitLauncher) throws {
        guard Self.isRepository(rootURL) else {
            throw GitError.notRepository(rootURL)
        }

        self.rootURL = rootURL
        self.launcher = launcher
    }

    // .git is a directory in a plain clone and a file in a worktree or a submodule
    static func isRepository(_ url: URL) -> Bool {
        FileManager.default.fileExists(atPath: url.appending(path: ".git").path(percentEncoded: false))
    }

    @concurrent
    func status() async throws -> GitStatus {
        let output = try run(["status", "--porcelain=v1", "-z", "--branch", "--untracked-files=all"])

        // --branch always prints the branch line, a script can fail without any message
        guard !output.isEmpty else {
            throw GitError.invalidExecutable(launcher.url, message: "")
        }

        return GitStatusParser.parse(output)
    }

    // the HEAD content after the smudge and end of line filters, so it matches what a checkout writes
    @concurrent
    func headContent(of path: String) async throws -> Data {
        try readHeadContent(of: path)
    }

    // blocking variant for callers that must answer synchronously, such as the file navigation
    func readHeadContent(of path: String) throws -> Data {
        try run(["cat-file", "--filters", "HEAD:\(path)"])
    }

    func workingFileURL(of path: String) -> URL {
        rootURL.appending(path: path)
    }

    private func run(_ arguments: [String]) throws -> Data {
        // optional locks would make a read only command write .git/index.lock
        try launcher.run(["-C", rootURL.path(percentEncoded: false), "--no-optional-locks"] + arguments)
    }
}
