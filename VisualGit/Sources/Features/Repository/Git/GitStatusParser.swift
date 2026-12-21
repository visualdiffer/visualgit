//
//  GitStatusParser.swift
//  VisualGit
//
//  Created by davide ficano on 20/12/26.
//  Copyright (c) 2026 visualdiffer.com
//

import Foundation

// parses the output of `git status --porcelain=v1 -z --branch`
enum GitStatusParser {
    private static let branchPrefix = "## "
    private static let statusLength = 2
    // "XY " precedes the path
    private static let pathOffset = 3

    static func parse(_ data: Data) -> GitStatus {
        var entries = data
            .split(separator: 0, omittingEmptySubsequences: true)
            .compactMap { String(bytes: $0, encoding: .utf8) }
            .makeIterator()

        var branch: String?
        var changes = [GitChange]()

        while let entry = entries.next() {
            if entry.hasPrefix(branchPrefix) {
                branch = branchName(String(entry.dropFirst(branchPrefix.count)))
                continue
            }
            guard entry.count > pathOffset else {
                continue
            }

            let status = Array(entry.prefix(statusLength))
            let path = String(entry.dropFirst(pathOffset))
            let indexStatus = status[0]
            let worktreeStatus = status[1]

            // renames and copies carry the source path in the following entry
            let originalPath = indexStatus == "R" || indexStatus == "C" ? entries.next() : nil

            if let kind = kind(indexStatus: indexStatus, worktreeStatus: worktreeStatus) {
                changes.append(GitChange(kind: kind, path: path, originalPath: originalPath))
            }
        }

        return GitStatus(
            branch: branch,
            changes: changes.sorted { $0.path.localizedStandardCompare($1.path) == .orderedAscending }
        )
    }

    // HEAD is compared with the working tree, so the index only matters to find where the file comes from
    private static func kind(indexStatus: Character, worktreeStatus: Character) -> GitChange.Kind? {
        switch (indexStatus, worktreeStatus) {
        case ("?", "?"):
            .untracked
        case ("!", "!"):
            nil
        // added to the index and then removed from disk, it exists on neither side
        case ("A", "D"):
            nil
        case ("U", _),
             (_, "U"),
             ("A", "A"),
             ("D", "D"):
            .conflicted
        case ("D", _),
             (_, "D"):
            .deleted
        case ("R", _):
            .renamed
        case ("C", _):
            .copied
        case ("A", _):
            .added
        case ("T", _),
             (_, "T"):
            .typeChanged
        default:
            .modified
        }
    }

    // "main...origin/main [ahead 1]" becomes "main", "No commits yet on main" becomes "main"
    private static func branchName(_ header: String) -> String {
        let noCommitsPrefix = "No commits yet on "
        let name = header.hasPrefix(noCommitsPrefix) ? String(header.dropFirst(noCommitsPrefix.count)) : header

        if let range = name.range(of: "...") {
            return String(name[..<range.lowerBound])
        }
        if let range = name.range(of: " ") {
            return String(name[..<range.lowerBound])
        }
        return name
    }
}
