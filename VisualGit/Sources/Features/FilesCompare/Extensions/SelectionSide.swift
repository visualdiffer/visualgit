//
//  SelectionSide.swift
//  VisualDiffer
//
//  Created by davide ficano on 20/12/26.
//  Copyright (c) 2026 visualdiffer.com
//

import AppKit

public struct SelectionSide: OptionSet, Sendable {
    public let rawValue: Int

    public static let left = SelectionSide(rawValue: 1 << 0)
    public static let right = SelectionSide(rawValue: 1 << 1)
    public static let both: SelectionSide = [.left, right]

    public init(rawValue: Int) {
        self.rawValue = rawValue
    }

    @MainActor
    public init(menuItem: NSMenuItem) {
        rawValue = menuItem.tag
    }
}
