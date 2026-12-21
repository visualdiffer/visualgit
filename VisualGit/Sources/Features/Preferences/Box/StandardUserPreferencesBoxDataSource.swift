//
//  StandardUserPreferencesBoxDataSource.swift
//  VisualDiffer
//
//  Created by davide ficano on 23/04/25.
//  Copyright (c) 2025 visualdiffer.com
//

import Foundation

class StandardUserPreferencesBoxDataSource: NSObject, PreferencesBoxDataSource {
    func preferenceBox(
        _: PreferencesBox,
        boolForKey key: CommonPrefs.Name
    ) -> Bool {
        CommonPrefs.shared.bool(forKey: key)
    }

    func preferenceBox(
        _: PreferencesBox,
        setBool value: Bool,
        forKey key: CommonPrefs.Name
    ) {
        CommonPrefs.shared.set(value, forKey: key)
    }

    func preferenceBox(_: PreferencesBox, isEnabled _: CommonPrefs.Name) -> Bool {
        true
    }
}
