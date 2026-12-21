//
//  RepositoryOutlineView.swift
//  VisualGit
//
//  Created by davide ficano on 20/12/26.
//  Copyright (c) 2026 visualdiffer.com
//

import AppKit

// opens the selected row with Return, Enter or Command-D, the keyboard counterparts of the double click
final class RepositoryOutlineView: NSOutlineView {
    private static let returnKeyCode: UInt16 = 36
    private static let enterKeyCode: UInt16 = 76
    private static let openKeyEquivalent = "d"
    private static let modifierKeys: NSEvent.ModifierFlags = [.command, .option, .control, .shift]

    // sent to target with the outline view as sender
    var openAction: Selector?

    override func keyDown(with event: NSEvent) {
        let isOpenKey = event.keyCode == Self.returnKeyCode || event.keyCode == Self.enterKeyCode

        if isOpenKey, event.modifierFlags.isDisjoint(with: Self.modifierKeys) {
            sendOpenAction()
            return
        }

        super.keyDown(with: event)
    }

    // handled here and not with a menu item: in the comparison window Edit menu Command-D selects a
    // section, so the standard menus do not use it
    override func performKeyEquivalent(with event: NSEvent) -> Bool {
        if window?.firstResponder === self,
           event.modifierFlags.intersection(Self.modifierKeys) == .command,
           event.charactersIgnoringModifiers?.lowercased() == Self.openKeyEquivalent {
            sendOpenAction()
            return true
        }

        return super.performKeyEquivalent(with: event)
    }

    private func sendOpenAction() {
        guard selectedRow >= 0, let openAction else {
            return
        }

        sendAction(openAction, to: target)
    }
}
