//
//  RepositoryHistoryCellView.swift
//  VisualGit
//
//  Created by davide ficano on 20/12/26.
//  Copyright (c) 2026 visualdiffer.com
//

import AppKit

// the repository path on the first line, the time it was last opened on the second
final class RepositoryHistoryCellView: NSTableCellView {
    private static let pathHeight: CGFloat = 24
    private static let padding: CGFloat = 4

    var pattern: String? {
        didSet {
            pathView.update(pattern: pattern ?? "")
        }
    }

    private lazy var pathView: FilePathTableCellView = createPathView()
    private lazy var timeField: NSTextField = createTimeField()

    convenience init(identifier: NSUserInterfaceItemIdentifier) {
        self.init(frame: .zero)
        self.identifier = identifier
    }

    override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)

        addSubview(pathView)
        addSubview(timeField)
        setupConstraints()
    }

    @available(*, unavailable, message: "use init(identifier:)")
    required init?(coder _: NSCoder) {
        nil
    }

    // the secondary color is unreadable on a selected row
    override var backgroundStyle: NSView.BackgroundStyle {
        didSet {
            timeField.textColor = backgroundStyle == .emphasized ? .controlTextColor : .secondaryLabelColor
        }
    }

    func update(entry: RepositoryHistoryEntry) {
        pathView.update(path: entry.path)
        timeField.objectValue = entry.lastOpened
    }

    private func createPathView() -> FilePathTableCellView {
        let view = FilePathTableCellView(frame: .zero)
        view.textField?.font = .systemFont(ofSize: NSFont.systemFontSize)
        view.translatesAutoresizingMaskIntoConstraints = false

        return view
    }

    private func createTimeField() -> NSTextField {
        let formatter = DateFormatter()
        formatter.dateFormat = DateFormatter.dateFormat(
            fromTemplate: "ddMMyyyyHHmmss",
            options: 0,
            locale: Locale.current
        )

        let view = NSTextField(labelWithString: "")
        view.formatter = formatter
        view.textColor = .secondaryLabelColor
        view.translatesAutoresizingMaskIntoConstraints = false

        return view
    }

    private func setupConstraints() {
        guard let pathText = pathView.textField else {
            return
        }

        NSLayoutConstraint.activate([
            pathView.leadingAnchor.constraint(equalTo: leadingAnchor, constant: Self.padding),
            pathView.trailingAnchor.constraint(equalTo: trailingAnchor),
            pathView.topAnchor.constraint(equalTo: topAnchor, constant: 2),
            pathView.heightAnchor.constraint(equalToConstant: Self.pathHeight),

            timeField.leadingAnchor.constraint(equalTo: pathText.leadingAnchor),
            timeField.trailingAnchor.constraint(equalTo: trailingAnchor),
            timeField.topAnchor.constraint(equalTo: pathView.bottomAnchor),
        ])
    }
}
