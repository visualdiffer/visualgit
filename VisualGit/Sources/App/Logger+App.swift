//
//  Logger+App.swift
//  VisualDiffer
//
//  Created by davide ficano on 17/10/25.
//  Copyright (c) 2025 visualdiffer.com
//

import Foundation
import os.log

extension Logger {
    static let subsystem = Bundle.main.bundleIdentifier ?? "visualgit"

    static let general = Logger(subsystem: subsystem, category: "General")
}
