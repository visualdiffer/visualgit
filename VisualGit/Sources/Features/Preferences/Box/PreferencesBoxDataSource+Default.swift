//
//  PreferencesBoxDataSource+Default.swift
//  VisualDiffer
//
//  Created by davide ficano on 24/11/25.
//  Copyright (c) 2025 visualdiffer.com
//

extension PreferencesBoxDataSource {
    func preferenceBox(_: PreferencesBox, boolForKey key: CommonPrefs.Name) -> Bool {
        fatalError("key \(key) not handled")
    }

    func preferenceBox(_: PreferencesBox, setBool _: Bool, forKey key: CommonPrefs.Name) {
        fatalError("key \(key) not handled")
    }

    func preferenceBox(_: PreferencesBox, isEnabled key: CommonPrefs.Name) -> Bool {
        fatalError("key \(key) not handled")
    }
}
