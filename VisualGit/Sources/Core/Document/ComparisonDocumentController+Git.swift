//
//  ComparisonDocumentController+Git.swift
//  VisualGit
//
//  Created by davide ficano on 20/12/26.
//  Copyright (c) 2026 visualdiffer.com
//

import Foundation

extension ComparisonDocumentController {
    // the HEAD side is a temporary copy so it is always read only, the working file is read only
    // until saving is enabled
    @discardableResult
    func openGitDiff(headURL: URL?, workingURL: URL?) throws -> ComparisonDocument? {
        try openDocumentWithBlock { document in
            guard let sessionDiff = document.sessionDiff else {
                return
            }

            sessionDiff.leftPath = headURL?.standardizingPath ?? ""
            sessionDiff.leftReadOnly = true
            sessionDiff.rightPath = workingURL?.standardizingPath ?? ""
            sessionDiff.rightReadOnly = !AppFeatures.isSavingEnabled
        }
    }
}
