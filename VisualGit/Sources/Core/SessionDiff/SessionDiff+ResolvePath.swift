//
//  SessionDiff+ResolvePath.swift
//  VisualDiffer
//
//  Created by davide ficano on 08/12/20.
//  Copyright (c) 2020 visualdiffer.com
//

import Foundation

@MainActor
extension SessionDiff {
    /**
     * Return the left or right path, if necessary resolve the symlink or choose path if not sandboxed
     * If the selected path is different from the current one update self.leftPath or self.rightPath
     * @param side the path side
     * @param alwaysResolveSymlinks determine if symlinks must be resolved
     * @return the selected path
     */
    func resolvePath(
        for side: Side,
        alwaysResolveSymlinks: Bool
    ) -> URL? {
        let resolveLeft = side == .left
        let resolvePath = resolveLeft ? leftPath : rightPath

        // if path is empty we are comparing a single file
        // so it isn't necessary to verify the path
        guard let resolvePath,
              !resolvePath.isEmpty else {
            return nil
        }

        let resolvedInfo = URL(filePath: resolvePath)
            .resolveSymLinksAndAliases(
                chooseFiles: true,
                chooseDirectories: false,
                panelTitle: side.panelTitle,
                alwaysResolveSymlinks: alwaysResolveSymlinks
            )
        // assign to sessionDiff only if path differs otherwise the document is considered dirty
        guard let (resolvedURL, selectedAnotherPath) = resolvedInfo else {
            return nil
        }

        if selectedAnotherPath {
            if resolveLeft {
                leftPath = resolvedURL.osPath
            } else {
                rightPath = resolvedURL.osPath
            }
        }

        return resolvedURL
    }
}

extension SessionDiff.Side {
    var panelTitle: String {
        switch self {
        case .left:
            String(localized: "Left File Not Accessible (Maybe required by sandbox)")
        case .right:
            String(localized: "Right File Not Accessible (Maybe required by sandbox)")
        }
    }
}
