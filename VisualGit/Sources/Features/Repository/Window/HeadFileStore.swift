//
//  HeadFileStore.swift
//  VisualGit
//
//  Created by davide ficano on 20/12/26.
//  Copyright (c) 2026 visualdiffer.com
//

import Foundation

// writes the HEAD versions into a temporary folder owned by a repository window
struct HeadFileStore {
    let folderURL: URL

    init() {
        folderURL = FileManager.default.temporaryDirectory
            .appending(path: "HEAD", directoryHint: .isDirectory)
            .appending(path: UUID().uuidString, directoryHint: .isDirectory)
    }

    // every file gets its own folder so the comparison shows the original file name
    func write(_ data: Data, path: String) throws -> URL {
        let fileURL = folderURL
            .appending(path: UUID().uuidString, directoryHint: .isDirectory)
            .appending(path: URL(filePath: path).lastPathComponent)

        try FileManager.default.createDirectory(
            at: fileURL.deletingLastPathComponent(),
            withIntermediateDirectories: true
        )
        try data.write(to: fileURL)

        return fileURL
    }

    func removeAll() {
        try? FileManager.default.removeItem(at: folderURL)
    }
}
