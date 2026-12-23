//
//  GitExecutableBox.swift
//  VisualGit
//
//  Created by davide ficano on 23/12/26.
//  Copyright (c) 2026 visualdiffer.com
//

import AppKit

class GitExecutableBox: PreferencesBox {
    private lazy var pathField: NSTextField = createPathField()
    private lazy var chooseButton = createButton(
        title: NSLocalizedString("Choose...", comment: ""),
        action: #selector(chooseExecutable)
    )
    private lazy var resetButton = createButton(
        title: NSLocalizedString("Reset", comment: ""),
        action: #selector(resetExecutable)
    )

    private lazy var scriptLinkButton: NSButton = createScriptLinkButton()

    override init(title: String) {
        super.init(title: title)

        setupViews()
    }

    private func setupViews() {
        contentView?.addSubview(pathField)
        contentView?.addSubview(chooseButton)
        contentView?.addSubview(resetButton)
        contentView?.addSubview(scriptLinkButton)

        resetButton.toolTip = NSLocalizedString("Use the git found automatically", comment: "")

        setupConstraints()
    }

    private func createPathField() -> NSTextField {
        let view = NSTextField(labelWithString: "")

        view.isSelectable = true
        view.lineBreakMode = .byTruncatingMiddle
        view.translatesAutoresizingMaskIntoConstraints = false

        // a long path is truncated, it never enlarges the panel
        view.setContentHuggingPriority(.defaultLow, for: .horizontal)
        view.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)

        return view
    }

    private func createButton(title: String, action: Selector) -> NSButton {
        let view = NSButton(title: title, target: self, action: action)

        view.translatesAutoresizingMaskIntoConstraints = false
        view.setContentHuggingPriority(.required, for: .horizontal)
        view.setContentCompressionResistancePriority(.required, for: .horizontal)

        return view
    }

    private func createScriptLinkButton() -> NSButton {
        let view = LinkButton(
            title: NSLocalizedString("Open Script Folder", comment: ""),
            target: self,
            action: #selector(openScriptFolder)
        )
        view.toolTip = NSLocalizedString("Add a script here, then choose it, to run any git", comment: "")
        view.translatesAutoresizingMaskIntoConstraints = false

        return view
    }

    private func setupConstraints() {
        guard let contentView else {
            return
        }

        // defaultHigh because NSTabView lays the panel out at 20 points while it is still detached,
        // there the margins alone do not fit and a required constraint would be broken
        let trailingConstraint = resetButton.trailingAnchor.constraint(equalTo: contentView.trailingAnchor)
        trailingConstraint.priority = .defaultHigh

        NSLayoutConstraint.activate([
            pathField.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 5),
            pathField.trailingAnchor.constraint(equalTo: chooseButton.leadingAnchor, constant: -5),
            pathField.centerYAnchor.constraint(equalTo: chooseButton.centerYAnchor),

            chooseButton.trailingAnchor.constraint(equalTo: resetButton.leadingAnchor, constant: -5),
            chooseButton.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 5),

            trailingConstraint,
            resetButton.topAnchor.constraint(equalTo: chooseButton.topAnchor),

            scriptLinkButton.leadingAnchor.constraint(equalTo: pathField.leadingAnchor),
            scriptLinkButton.topAnchor.constraint(equalTo: chooseButton.bottomAnchor, constant: 5),
        ])
    }

    @objc
    func chooseExecutable(_: AnyObject) {
        chooseButton.isEnabled = false
        resetButton.isEnabled = false

        Task {
            await GitExecutableChooser.choose()
            reloadData()
        }
    }

    @objc
    func resetExecutable(_: AnyObject) {
        GitExecutable.removeCustom()
        reloadData()
    }

    @objc
    func openScriptFolder(_: AnyObject) {
        guard let folderURL = GitExecutable.scriptsFolderURL else {
            return
        }

        NSWorkspace.shared.show(inFinder: [folderURL.osPath])
    }

    override func reloadData() {
        let customURL = GitExecutable.customURL
        let path = (customURL ?? GitExecutable.find())?.osPath

        pathField.stringValue = path ?? NSLocalizedString("<None>", comment: "")
        pathField.toolTip = path
        chooseButton.isEnabled = true
        resetButton.isEnabled = customURL != nil
    }
}
