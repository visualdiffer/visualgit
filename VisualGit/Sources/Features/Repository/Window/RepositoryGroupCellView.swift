//
//  RepositoryGroupCellView.swift
//  VisualGit
//
//  Created by davide ficano on 21/12/26.
//  Copyright (c) 2026 visualdiffer.com
//

import AppKit

// the group title in bold followed by its dimmed file count
class RepositoryGroupCellView: NSTableCellView {
    private static let spacing: CGFloat = 6

    private let titleField = createField(font: .boldSystemFont(ofSize: NSFont.systemFontSize))
    private let countField = createField(font: .systemFont(ofSize: NSFont.systemFontSize))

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

    func show(_ group: RepositoryChangeGroup) {
        titleField.stringValue = group.title
        countField.stringValue = group.countDescription
        updateColors()
    }

    private func updateColors() {
        if backgroundStyle == .emphasized {
            titleField.textColor = .alternateSelectedControlTextColor
            countField.textColor = .alternateSelectedControlTextColor.withAlphaComponent(0.75)
        } else {
            titleField.textColor = .labelColor
            countField.textColor = CommonPrefs.shared.repositoryColor(.filePath)
        }
    }

    private func setupViews() {
        addSubview(titleField)
        addSubview(countField)
        textField = titleField

        titleField.setContentCompressionResistancePriority(.defaultHigh, for: .horizontal)
        countField.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)

        NSLayoutConstraint.activate([
            titleField.leadingAnchor.constraint(equalTo: leadingAnchor),
            titleField.centerYAnchor.constraint(equalTo: centerYAnchor),
            countField.leadingAnchor.constraint(equalTo: titleField.trailingAnchor, constant: Self.spacing),
            countField.trailingAnchor.constraint(lessThanOrEqualTo: trailingAnchor),
            countField.firstBaselineAnchor.constraint(equalTo: titleField.firstBaselineAnchor),
        ])
    }

    private static func createField(font: NSFont) -> NSTextField {
        let field = NSTextField(labelWithString: "")
        field.font = font
        field.lineBreakMode = .byTruncatingTail
        field.translatesAutoresizingMaskIntoConstraints = false

        return field
    }
}
