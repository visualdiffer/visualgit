//
//  AppDelegate.swift
//  VisualGit
//
//  Created by davide ficano on 30/07/11.
//  Copyright (c) 2011 visualdiffer.com
//

import AppKit

@MainActor
class AppDelegate: NSObject, NSApplicationDelegate {
    #if SPARKLE_ENABLED
        private var appUpdater = AppUpdater()
    #endif
    private var appearanceObservation: NSKeyValueObservation?

    lazy var preferences = Preferences()

    func applicationWillFinishLaunching(_: Notification) {
        initDefaults()
        NSAppearance.change()
        // ensure the colors are correctly updated after appearance change
        CommonPrefs.shared.appearanceChanged(postNotification: true)
    }

    func applicationDidFinishLaunching(_: Notification) {
        appearanceObservation = NSApp.observe(\.effectiveAppearance, options: [.new]) { app, _ in
            CommonPrefs.shared.appearanceChanged(postNotification: false)

            IconUtils.shared.refresh()

            // notify change only after the cache is cleared
            NotificationCenter.default.postAppAppearanceDidChange(object: app)
        }
        #if SPARKLE_ENABLED
            appUpdater.configure()
        #endif

        RepositoryOpener.chooseRepository()

        Task {
            await GitExecutableChooser.chooseIfMissing()
        }
    }

    func applicationWillTerminate(_: Notification) {
        appearanceObservation?.invalidate()
        appearanceObservation = nil
    }

    // the app starts from a repository, never from an empty document
    func applicationShouldOpenUntitledFile(_: NSApplication) -> Bool {
        false
    }

    func applicationShouldHandleReopen(_: NSApplication, hasVisibleWindows: Bool) -> Bool {
        if !hasVisibleWindows {
            RepositoryOpener.chooseRepository()
        }
        return true
    }

    @objc
    func showPreferences(_ sender: Any?) {
        preferences.show(sender)
    }

    private func initDefaults() {
        if let defaultsPath = Bundle.main.url(forResource: "Defaults", withExtension: "plist"),
           let data = try? Data(contentsOf: defaultsPath),
           let defaultsDict = try? PropertyListSerialization.propertyList(
               from: data,
               options: [],
               format: nil
           ) as? [String: Any] {
            UserDefaults.standard.register(defaults: defaultsDict)
        }
    }

    // explicitly enables secure restorable state to suppress the Xcode console warning
    func applicationSupportsSecureRestorableState(_: NSApplication) -> Bool {
        true
    }
}
