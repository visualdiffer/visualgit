//
//  RepositoryHistory.swift
//  VisualGit
//
//  Created by davide ficano on 20/12/26.
//  Copyright (c) 2026 visualdiffer.com
//

import Foundation
import os.log

struct RepositoryHistoryEntry: Codable, Equatable, Sendable {
    let path: String
    let lastOpened: Date

    var url: URL {
        URL(filePath: path, directoryHint: .isDirectory)
    }
}

// the repositories opened recently, the most recent first
@MainActor
final class RepositoryHistory {
    static let shared = RepositoryHistory()

    private static let defaultsKey = "repositoryHistory"
    private static let maximumCount = 50

    private(set) var entries: [RepositoryHistoryEntry]

    private init() {
        entries = Self.load()
    }

    func add(_ url: URL) {
        let path = url.standardizingPath

        entries.removeAll { $0.path == path }
        entries.insert(RepositoryHistoryEntry(path: path, lastOpened: Date()), at: 0)
        if entries.count > Self.maximumCount {
            entries.removeLast(entries.count - Self.maximumCount)
        }

        save()
    }

    func remove(paths: Set<String>) {
        entries.removeAll { paths.contains($0.path) }

        save()
    }

    private func save() {
        do {
            try UserDefaults.standard.set(JSONEncoder().encode(entries), forKey: Self.defaultsKey)
        } catch {
            Logger.general.error("Unable to save the repository history \(error)")
        }
    }

    private static func load() -> [RepositoryHistoryEntry] {
        guard let data = UserDefaults.standard.data(forKey: defaultsKey) else {
            return []
        }

        do {
            return try JSONDecoder().decode([RepositoryHistoryEntry].self, from: data)
        } catch {
            Logger.general.error("Unable to read the repository history \(error)")
            return []
        }
    }
}
