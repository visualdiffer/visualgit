//
//  CommonPrefs+Name.swift
//  VisualDiffer
//
//  Created by davide ficano on 09/09/25.
//  Copyright (c) 2025 visualdiffer.com
//

public extension CommonPrefs {
    struct Name: Hashable, Sendable {
        let rawValue: String

        static let confirmReloadFiles = Name(rawValue: "reloadFiles")
        static let confirmShowInFinder = Name(rawValue: "showInFinder")
        static let confirmDontAskToSaveSession = Name(rawValue: "dontAskToSaveSession")

        static let colorsConfigPath = Name(rawValue: "colorsConfigPath")
        static let escCloseWindow = Name(rawValue: "escCloseWindow")

        static let alwaysResolveSymlinks = Name(rawValue: "alwaysResolveSymlinks")

        static let folderListingFont = Name(rawValue: "folderListingFont")

        static let fileTextFont = Name(rawValue: "fileTextFont")

        static let tabWidth = Name(rawValue: "tabWidth")
        static let defaultEncoding = Name(rawValue: "defaultEncoding")
        static let fileColorsMap = Name(rawValue: "fileColorsMap")
        static let hideFileDiffDetails = Name(rawValue: "hideFileDiffDetails")

        init(rawValue: String) {
            self.rawValue = rawValue
        }
    }
}
