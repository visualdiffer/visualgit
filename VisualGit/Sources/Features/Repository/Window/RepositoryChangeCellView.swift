//
//  RepositoryChangeCellView.swift
//  VisualGit
//
//  Created by davide ficano on 21/12/26.
//  Copyright (c) 2026 visualdiffer.com
//

import AppKit
import UniformTypeIdentifiers

// shows the file icon, the name colored by its status and the folder relative to the repository root, dimmed
class RepositoryChangeCellView: NSTableCellView {
    private static let spacing: CGFloat = 6
    private static let iconSize: CGFloat = 16

    private var colorAttribute = RepositoryColorAttribute.modified

    private let iconView = createIconView()
    private let nameField = createField(lineBreakMode: .byTruncatingTail)
    private let pathField = createField(lineBreakMode: .byTruncatingMiddle)

    override var backgroundStyle: NSView.BackgroundStyle {
        didSet {
            updateColors()
        }
    }

    init(identifier: NSUserInterfaceItemIdentifier) {
        super.init(frame: .zero)

        self.identifier = identifier
        setupViews()
    }

    @available(*, unavailable, message: "use init(identifier:)")
    required init?(coder _: NSCoder) {
        nil
    }

    func show(_ change: GitChange, repositoryName: String) {
        colorAttribute = change.kind.colorAttribute
        iconView.image = Self.icon(for: change.fileName)
        nameField.stringValue = change.fileName
        pathField.stringValue = change.displayFolder(repositoryName: repositoryName)
        toolTip = "\(change.kind.title): \(change.displayPath)"
        updateColors()
    }

    // the colors come from the scheme, so they are read again on every refresh to follow the appearance
    private func updateColors() {
        if backgroundStyle == .emphasized {
            nameField.textColor = .alternateSelectedControlTextColor
            pathField.textColor = .alternateSelectedControlTextColor.withAlphaComponent(0.75)
        } else {
            nameField.textColor = CommonPrefs.shared.repositoryColor(colorAttribute)
            pathField.textColor = CommonPrefs.shared.repositoryColor(.filePath)
        }
    }

    private func setupViews() {
        addSubview(iconView)
        addSubview(nameField)
        addSubview(pathField)
        imageView = iconView
        textField = nameField

        // the name stays readable, the folder is truncated first
        nameField.setContentCompressionResistancePriority(.defaultHigh, for: .horizontal)
        nameField.setContentHuggingPriority(.defaultHigh, for: .horizontal)
        pathField.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        pathField.setContentHuggingPriority(.defaultLow, for: .horizontal)

        NSLayoutConstraint.activate([
            iconView.leadingAnchor.constraint(equalTo: leadingAnchor),
            iconView.centerYAnchor.constraint(equalTo: centerYAnchor),
            iconView.widthAnchor.constraint(equalToConstant: Self.iconSize),
            iconView.heightAnchor.constraint(equalToConstant: Self.iconSize),

            nameField.leadingAnchor.constraint(equalTo: iconView.trailingAnchor, constant: Self.spacing),
            nameField.centerYAnchor.constraint(equalTo: centerYAnchor),
            pathField.leadingAnchor.constraint(equalTo: nameField.trailingAnchor, constant: Self.spacing),
            pathField.trailingAnchor.constraint(lessThanOrEqualTo: trailingAnchor),
            pathField.firstBaselineAnchor.constraint(equalTo: nameField.firstBaselineAnchor),
        ])
    }

    // the icon comes from the file extension, the sandbox may deny reading the file itself
    private static func icon(for fileName: String) -> NSImage {
        let pathExtension = (fileName as NSString).pathExtension
        let type = UTType(filenameExtension: pathExtension) ?? .data

        return NSWorkspace.shared.icon(for: type)
    }

    private static func createIconView() -> NSImageView {
        let view = NSImageView()
        view.imageScaling = .scaleProportionallyUpOrDown
        view.translatesAutoresizingMaskIntoConstraints = false

        return view
    }

    private static func createField(lineBreakMode: NSLineBreakMode) -> NSTextField {
        let field = NSTextField(labelWithString: "")
        field.lineBreakMode = lineBreakMode
        field.translatesAutoresizingMaskIntoConstraints = false

        return field
    }
}
