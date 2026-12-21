//
//  SessionTypeError.swift
//  VisualDiffer
//
//  Created by davide ficano on 08/09/25.
//  Copyright (c) 2025 visualdiffer.com
//

import Foundation

// a compared file no longer exists, an empty path is a missing side and is never checked
enum SessionTypeError: Error {
    case missingFiles(leftExists: Bool, rightExists: Bool)

    static func checkFiles(leftPath: String, rightPath: String) throws {
        let fileManager = FileManager.default
        let leftExists = leftPath.isEmpty || fileManager.fileExists(atPath: leftPath)
        let rightExists = rightPath.isEmpty || fileManager.fileExists(atPath: rightPath)

        if !leftExists || !rightExists {
            throw missingFiles(leftExists: leftExists, rightExists: rightExists)
        }
    }
}

extension SessionTypeError: LocalizedError {
    var errorDescription: String? {
        switch self {
        case let .missingFiles(leftExists, rightExists):
            switch (leftExists, rightExists) {
            case (false, false):
                String(localized: "The specified files no longer exist")
            case (false, _):
                String(localized: "Left file no longer exists")
            default:
                String(localized: "Right file no longer exists")
            }
        }
    }
}
