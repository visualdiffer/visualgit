//
//  main.swift
//  VisualGit
//
//  Created by davide ficano on 20/12/26.
//  Copyright (c) 2026 visualdiffer.com
//

import AppKit

// the first NSDocumentController instantiated becomes the shared one, it must exist before AppKit asks for it
_ = ComparisonDocumentController()

let app = NSApplication.shared
let appDelegate = AppDelegate()
app.delegate = appDelegate
app.mainMenu = MainMenuBuilder.build()

app.run()
