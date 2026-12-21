//
//  ComparisonDocument.swift
//  VisualDiffer
//
//  Created by davide ficano on 09/11/10.
//  Copyright (c) 2010 visualdiffer.com
//

import AppKit

protocol DocumentWindowControllerDelegate: AnyObject {
    func canClose(_ document: ComparisonDocument) -> Bool
}

// the attribute @objc is necessary to work correctly in Swift
@objc(ComparisonDocument)
public class ComparisonDocument: NSPersistentDocument {
    private var windowController: NSWindowController?
    private var documentManagedObjectModel: NSManagedObjectModel?

    // Cocoa can call [self close] multiple times so we must check it manually
    // see http://lists.apple.com/archives/cocoa-dev/2012/Sep/msg00428.html
    private var isClosed = false

    private var isMarkingEdited = true

    var parentSession: DiffOpenerDelegate?

    // MARK: - sessionDiff field

    private var _sessionDiff: SessionDiff?

    var sessionDiff: SessionDiff? {
        get {
            if _sessionDiff != nil {
                return _sessionDiff
            }

            guard let moc = managedObjectContext else {
                fatalError("managedObjectContext is nil")
            }

            let fetchRequest = SessionDiff.fetchRequest()

            do {
                _sessionDiff = try moc.fetch(fetchRequest).first
            } catch {
                presentError(error)
            }

            return _sessionDiff
        }

        set {
            _sessionDiff = newValue
        }
    }

    // preserves the current opt-out and suppresses the Xcode console warning
    override public class var autosavesInPlace: Bool {
        false
    }

    // MARK: - init

    override public init() {
        super.init()

        // the app has no undo/redo, the Core Data undo manager would only feed the document change
        // tracking and its snapshots can roll back the model while the document is closing
        if let moc = managedObjectContext {
            moc.undoManager = nil

            NotificationCenter.default.addObserver(
                self,
                selector: #selector(sessionObjectsDidChange),
                name: NSManagedObjectContext.didChangeObjectsNotification,
                object: moc
            )
        }
    }

    // —initWithType:error:—that is called only when a new document is created, not when it is subsequently reopened.
    @MainActor
    convenience init(type _: String) throws {
        self.init()

        guard let moc = managedObjectContext else {
            return
        }

        updateWithoutMarkingEdited {
            moc.rollback()
            _sessionDiff = SessionDiff.newObject(moc)
        }
    }

    override open nonisolated func read(from absoluteURL: URL, ofType typeName: String) throws {
        try super.read(from: absoluteURL, ofType: typeName)

        try MainActor.assumeIsolated {
            try updateWithoutMarkingEdited {
                try isReadSessionDiffValid()
            }
        }
    }

    // the session is never written, these are the actions a responder chain can still deliver
    override open func save(_ sender: Any?) {
        guard AppFeatures.isSavingEnabled else {
            return
        }

        super.save(sender)

        // If user drags path ensure it is saved as secure bookmark
        guard let sessionDiff else {
            return
        }

        if let leftURL = sessionDiff.leftURL {
            SecureBookmark.shared.add(leftURL)
        }

        if let rightURL = sessionDiff.rightURL {
            SecureBookmark.shared.add(rightURL)
        }
    }

    func isReadSessionDiffValid() throws {
        guard let sessionDiff,
              let leftPath = sessionDiff.leftPath,
              let rightPath = sessionDiff.rightPath else {
            throw DocumentError.invalidSessionData
        }

        let leftSecureURL = SecureBookmark.shared.secure(fromBookmark: sessionDiff.leftURL, startSecured: true)
        defer {
            SecureBookmark.shared.stopAccessing(url: leftSecureURL)
        }

        let rightSecureURL = SecureBookmark.shared.secure(fromBookmark: sessionDiff.rightURL, startSecured: true)
        defer {
            SecureBookmark.shared.stopAccessing(url: rightSecureURL)
        }

        try SessionTypeError.checkFiles(leftPath: leftPath, rightPath: rightPath)
    }

    override open func saveAs(_ sender: Any?) {
        guard AppFeatures.isSavingEnabled else {
            return
        }

        super.saveAs(sender)
    }

    override open func saveTo(_ sender: Any?) {
        guard AppFeatures.isSavingEnabled else {
            return
        }

        super.saveTo(sender)
    }

    override public func prepareSavePanel(_ savePanel: NSSavePanel) -> Bool {
        // Prepare a suggested file name only if the document is new (ie never saved before)
        if fileURL != nil {
            return super.prepareSavePanel(savePanel)
        }
        guard let sessionDiff,
              var leftName = fileName(sessionDiff.leftPath),
              var rightName = fileName(sessionDiff.rightPath),
              let defaultType = NSDocumentController.shared.defaultType,
              let ext = fileNameExtension(forType: defaultType, saveOperation: .saveOperation) else {
            return super.prepareSavePanel(savePanel)
        }

        if leftName.isEmpty {
            leftName = rightName
        }
        if rightName.isEmpty {
            rightName = leftName
        }
        savePanel.nameFieldStringValue = if leftName == rightName {
            String(format: "%@.%@", leftName, ext)
        } else {
            String(format: "%@ vs %@.%@", leftName, rightName, ext)
        }

        return true
    }

    func fileName(_ absolutePath: String?) -> String? {
        guard let absolutePath else {
            return nil
        }

        let dotSet = CharacterSet(charactersIn: ".")

        var url = URL(filePath: absolutePath)
        url.deletePathExtension()

        return url.lastPathComponent.trimmingCharacters(in: dotSet)
    }

    override public func makeWindowControllers() {
        guard let sessionDiff,
              sessionDiff.leftPath != nil,
              sessionDiff.rightPath != nil else {
            super.makeWindowControllers()
            return
        }

        let fwc = FilesWindowController()
        windowController = fwc
        addWindowController(fwc)
        fwc.startComparison()

        // disable restoration for new documents
        // otherwise when the application restarts it restores an invalid document
        if fileURL == nil {
            windowController?.window?.isRestorable = false
        }
    }

    override public func canClose(withDelegate delegate: Any, shouldClose shouldCloseSelector: Selector?, contextInfo: UnsafeMutableRawPointer?) {
        if let delegate = windowController as? DocumentWindowControllerDelegate,
           delegate.canClose(self) {
            close()
        }

        super.canClose(withDelegate: delegate, shouldClose: shouldCloseSelector, contextInfo: contextInfo)
    }

    override public func close() {
        if isClosed {
            super.close()
            return
        }
        isClosed = true

        // the change notification is posted only when the context processes its pending changes,
        // so flush them or a change made during this same event is not counted yet
        managedObjectContext?.processPendingChanges()

        super.close()
    }

    override public nonisolated func write(
        to absoluteURL: URL,
        ofType typeName: String,
        for saveOperation: NSDocument.SaveOperationType,
        originalContentsURL absoluteOriginalContentsURL: URL?
    ) throws {
        try super.write(
            to: absoluteURL,
            ofType: typeName,
            for: saveOperation,
            originalContentsURL: absoluteOriginalContentsURL
        )

        // documents never saved (eg new documents) has restoration disabled but now
        // they can safety restored as application restart time
        MainActor.assumeIsolated {
            windowController?.window?.isRestorable = true
        }
    }

    // VisualGit never saves sessions, the compared files have their own dirty state
    override public var isDocumentEdited: Bool {
        false
    }

    override public var managedObjectModel: NSManagedObjectModel? {
        // By default the Core Data framework creates a merged model from all models in the application bundle
        // so we force it to use only the document model
        if documentManagedObjectModel == nil {
            if let modelURL = Bundle.main.url(forResource: "MyDocument", withExtension: "momd") {
                documentManagedObjectModel = NSManagedObjectModel(contentsOf: modelURL)
            }
        }
        return documentManagedObjectModel
    }

    // displayName is declared as null_resettable so the unwrap is by design
    // swiftlint:disable:next implicitly_unwrapped_optional
    override public var displayName: String! {
        get {
            // Show title using the sessionDiff path instead of the resolved one
            guard let sessionDiff,
                  var leftPath = sessionDiff.leftPath,
                  let rightPath = sessionDiff.rightPath else {
                return super.displayName
            }

            if leftPath.isEmpty, rightPath.isEmpty {
                return super.displayName
            }
            let leftName = URL(filePath: leftPath).lastPathComponent
            let rightName = URL(filePath: rightPath).lastPathComponent

            if leftName != rightName {
                return String(
                    format: "%@ - %@ <=> %@",
                    super.displayName,
                    leftName,
                    rightName
                )
            }
            if leftPath.isEmpty {
                leftPath = rightPath
            }
            return String(
                format: "%@ - %@",
                super.displayName,
                leftName
            )
        }

        set {
            super.displayName = newValue
        }
    }

    // update the sessionDiff without considering it a change made by the user
    func updateWithoutMarkingEdited(_ block: () throws -> Void) rethrows {
        // changes made before the block are the user's, mark them before turning the flag off
        managedObjectContext?.processPendingChanges()

        isMarkingEdited = false
        defer {
            // flush the changes so the notification is delivered while the flag is still off
            managedObjectContext?.processPendingChanges()
            isMarkingEdited = true
        }

        try block()
    }

    @objc
    private func sessionObjectsDidChange(_ notification: Notification) {
        guard isMarkingEdited else {
            return
        }

        // a refreshed or invalidated object is not a modification
        let changeKeys = [NSInsertedObjectsKey, NSUpdatedObjectsKey, NSDeletedObjectsKey]
        let isChanged = changeKeys.contains {
            !((notification.userInfo?[$0] as? Set<NSManagedObject>)?.isEmpty ?? true)
        }

        if isChanged {
            updateChangeCount(.changeDone)
        }
    }
}
