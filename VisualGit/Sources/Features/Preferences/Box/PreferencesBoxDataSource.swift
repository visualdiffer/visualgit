//
//  PreferencesBoxDataSource.swift
//  VisualDiffer
//
//  Created by davide ficano on 23/04/25.
//  Copyright (c) 2025 visualdiffer.com
//

protocol PreferencesBoxDataSource: AnyObject {
    func preferenceBox(
        _ preferencesBox: PreferencesBox,
        boolForKey key: CommonPrefs.Name
    ) -> Bool
    func preferenceBox(
        _ preferencesBox: PreferencesBox,
        setBool value: Bool,
        forKey key: CommonPrefs.Name
    )

    func preferenceBox(_ preferencesBox: PreferencesBox, isEnabled key: CommonPrefs.Name) -> Bool
}
