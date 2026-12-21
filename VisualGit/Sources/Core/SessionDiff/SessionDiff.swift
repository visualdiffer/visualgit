//
//  SessionDiff.swift
//  VisualDiffer
//
//  Created by davide ficano on 09/11/10.
//  Copyright (c) 2010 visualdiffer.com
//

import Foundation
import CoreData

// the comparison of two files, an empty path is the missing side of an added or deleted file
@objc(SessionDiff)
public class SessionDiff: NSManagedObject {
    // leftPath and rightPath are computed properties because they standardize the value
    @NSManaged var leftReadOnly: Bool
    @NSManaged var rightReadOnly: Bool
}

extension SessionDiff {
    static let entityName = "Session"

    var leftURL: URL? {
        toURL(path: leftPath)
    }

    var rightURL: URL? {
        toURL(path: rightPath)
    }

    @nonobjc
    public class func fetchRequest() -> NSFetchRequest<SessionDiff> {
        NSFetchRequest<SessionDiff>(entityName: entityName)
    }

    static func newObject(_ moc: NSManagedObjectContext) -> SessionDiff? {
        NSEntityDescription.insertNewObject(
            forEntityName: entityName,
            into: moc
        ) as? SessionDiff
    }

    override open func awakeFromInsert() {
        super.awakeFromInsert()

        extraData = ExtraData.fromUserDefaults()
    }

    var leftPath: String? {
        get { pathValue("leftPath") }
        set { setPathValue(forKey: "leftPath", path: newValue) }
    }

    var rightPath: String? {
        get { pathValue("rightPath") }
        set { setPathValue(forKey: "rightPath", path: newValue) }
    }

    private func pathValue(_ keyName: String) -> String? {
        willAccessValue(forKey: keyName)
        let value = primitiveValue(forKey: keyName) as? String
        didAccessValue(forKey: keyName)

        return value
    }

    private func setPathValue(forKey keyName: String, path: String?) {
        let value = path?.standardizingPath

        willChangeValue(forKey: keyName)
        setPrimitiveValue(value, forKey: keyName)
        didChangeValue(forKey: keyName)
    }

    private func toURL(path: String?) -> URL? {
        guard let path,
              !path.isEmpty else {
            return nil
        }

        return URL(filePath: path, directoryHint: .notDirectory)
    }
}
