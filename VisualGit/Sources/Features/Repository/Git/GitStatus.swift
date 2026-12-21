//
//  GitStatus.swift
//  VisualGit
//
//  Created by davide ficano on 20/12/26.
//  Copyright (c) 2026 visualdiffer.com
//

import Foundation

struct GitStatus: Sendable {
    let branch: String?
    let changes: [GitChange]
}
