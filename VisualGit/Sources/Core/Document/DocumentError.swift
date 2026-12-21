//
//  DocumentError.swift
//  VisualDiffer
//
//  Created by davide ficano on 26/12/10.
//  Copyright (c) 2010 visualdiffer.com
//

import Foundation

enum DocumentError: Error {
    case invalidSessionData
}

extension DocumentError: LocalizedError {
    var errorDescription: String? {
        switch self {
        case .invalidSessionData:
            NSLocalizedString("Invalid session data; maybe the file is corrupted", comment: "")
        }
    }
}
