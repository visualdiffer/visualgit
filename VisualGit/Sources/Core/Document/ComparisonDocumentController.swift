//
//  ComparisonDocumentController.swift
//  VisualDiffer
//
//  Created by davide ficano on 24/08/11.
//  Copyright (c) 2011 visualdiffer.com
//

import AppKit

enum MainMenu: Int {
    case application
    case file
    case edit
    case navigate
    case actions
    case view
    case window
    case help
}

class ComparisonDocumentController: NSDocumentController {
    override class var shared: ComparisonDocumentController {
        guard let controller = NSDocumentController.shared as? ComparisonDocumentController else {
            preconditionFailure("NSDocumentController.shared is not ComparisonDocumentController — check main.swift")
        }

        return controller
    }

    // the only entry point is a git repository, documents are never created from the File menu
    override func newDocument(_: Any?) {
        RepositoryOpener.chooseRepository()
    }

    override func openDocument(_: Any?) {
        RepositoryOpener.chooseRepository()
    }

    // MARK: - SessionDiff related methods

    /**
     * Open document and allows to update the sessionDiff without mark it as edited
     */
    @discardableResult
    func openDocumentWithBlock(_ block: (ComparisonDocument) -> Void) throws -> ComparisonDocument? {
        let docController = NSDocumentController.shared
        guard let defaultType = docController.defaultType,
              let doc = try? docController.makeUntitledDocument(ofType: defaultType) as? ComparisonDocument,
              let moc = doc.managedObjectContext else {
            return nil
        }

        doc.updateWithoutMarkingEdited {
            moc.rollback()
            doc.sessionDiff = SessionDiff.newObject(moc)
            block(doc)
        }

        docController.addDocument(doc)
        doc.makeWindowControllers()
        doc.showWindows()

        return doc
    }
}
