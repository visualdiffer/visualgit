//
//  RepositoryWindowController+DiffOpener.swift
//  VisualGit
//
//  Created by davide ficano on 20/12/26.
//  Copyright (c) 2026 visualdiffer.com
//

import AppKit

// MARK: - DiffOpenerDelegate

extension RepositoryWindowController: DiffOpenerDelegate {
    func addChildDocument(_ document: ComparisonDocument) {
        childDocuments.append(document)
        document.parentSession = self
    }

    func removeChildDocument(_ document: ComparisonDocument) {
        guard let index = childDocuments.firstIndex(where: { $0 === document }) else {
            return
        }

        childDocuments.remove(at: index)
        document.parentSession = nil
    }

    func openNextDifference(from leftPath: String?, rightPath: String?, block: DiffOpenerDelegateBlock) {
        moveToChange(from: leftPath, rightPath: rightPath, step: 1, block: block)
    }

    func openPreviousDifference(from leftPath: String?, rightPath: String?, block: DiffOpenerDelegateBlock) {
        moveToChange(from: leftPath, rightPath: rightPath, step: -1, block: block)
    }

    // the HEAD side lives in a temporary folder, both sides suggest the working tree folder
    func parentPaths(from leftPath: String?, rightPath: String?) -> (leftParentPath: String, rightParentPath: String)? {
        guard let index = changeIndex(leftPath: leftPath, rightPath: rightPath) else {
            return nil
        }

        let parentPath = repository.workingFileURL(of: changes[index].path)
            .deletingLastPathComponent()
            .standardizingPath

        return (parentPath, parentPath)
    }

    func removeAllChildDocuments() {
        for document in childDocuments {
            document.parentSession = nil
        }
        childDocuments.removeAll()
    }

    // the move starts from the row selected in this window, so the user can pick where to go on from;
    // without a selection it starts from the file shown by the comparison window
    private func moveToChange(
        from leftPath: String?,
        rightPath: String?,
        step: Int,
        block: DiffOpenerDelegateBlock
    ) {
        let currentIndex = selectedChangeIndex
            ?? changeIndex(leftPath: leftPath, rightPath: rightPath)
            ?? -1
        let targetIndex = currentIndex + step

        // the block answers for the missing file too, the caller shows that there is none
        guard currentIndex >= 0 || step > 0, changes.indices.contains(targetIndex) else {
            _ = block(nil, nil)
            return
        }

        let change = changes[targetIndex]
        let headPath: String
        do {
            headPath = try change.headPath.map {
                try storeHeadCopy(repository.readHeadContent(of: $0), headPath: $0, change: change).standardizingPath
            } ?? ""
        } catch {
            NSAlert(error: error).runModal()
            return
        }

        // missing sides are empty paths, as openGitDiff stores them
        guard block(headPath, workingURL(of: change)?.standardizingPath ?? "") else {
            return
        }

        selectChange(at: targetIndex)
    }

    // the change compared by a window, matched on its working file or on its HEAD copy
    private func changeIndex(leftPath: String?, rightPath: String?) -> Int? {
        if let rightPath, !rightPath.isEmpty,
           let index = changes.firstIndex(where: {
               $0.hasWorkingFile && repository.workingFileURL(of: $0.path).standardizingPath == rightPath
           }) {
            return index
        }

        guard let leftPath, let changePath = headCopies[leftPath] else {
            return nil
        }

        return changes.firstIndex { $0.path == changePath }
    }
}
