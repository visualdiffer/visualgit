//
//  RepositoryWindowController.swift
//  VisualGit
//
//  Created by davide ficano on 20/12/26.
//  Copyright (c) 2026 visualdiffer.com
//

import AppKit

class RepositoryWindowController: NSWindowController, NSWindowDelegate {
    private static let initialSize = NSSize(width: 720, height: 520)
    private static let minimumSize = NSSize(width: 420, height: 260)
    private static let rowHeight: CGFloat = 22
    private static let barPadding: CGFloat = 8
    private static let sideBarWidth: CGFloat = 36
    private static let sideBarSpacing: CGFloat = 4
    // the symbols are taller than the size reported by the button, a fixed area keeps them apart
    private static let sideBarButtonSize: CGFloat = 28
    private static let sideBarIconSize: CGFloat = 16

    let repository: GitRepository

    // the changes in display order, with their outline items; navigation moves along this order
    private(set) var changes = [GitChange]()
    private(set) var changeItems = [RepositoryChangeItem]()
    private(set) var groups = [RepositoryChangeGroup]()
    // groups start expanded, the ones closed by the user stay closed across refreshes
    var collapsedGroups = Set<RepositoryChangeGroup.Kind>()
    private var refreshTask: Task<Void, Never>?
    private let headFiles = HeadFileStore()
    // the comparison windows opened from here, they ask this window for the previous and next file
    var childDocuments = [ComparisonDocument]()
    // the temporary HEAD copies and the change they belong to, a deleted file has no working path to match
    private(set) var headCopies = [String: String]()

    private(set) lazy var outlineView: RepositoryOutlineView = createOutlineView()
    private lazy var sideBar: NSStackView = createSideBar()
    private lazy var scrollView: NSScrollView = createScrollView()
    private lazy var statusLabel: NSTextField = createStatusLabel()
    private lazy var emptyLabel: NSTextField = createEmptyLabel()

    init(repository: GitRepository) {
        self.repository = repository

        super.init(window: Self.createWindow())

        window?.title = String(localized: "Local Changes")
        window?.subtitle = repository.name
        window?.representedURL = repository.rootURL
        window?.delegate = self
        window?.setFrameAutosaveName("repositoryWindowFrame")

        setupViews()
        // the keyboard works on the changes list as soon as the window opens
        window?.initialFirstResponder = outlineView
        window?.makeFirstResponder(outlineView)

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(appAppearanceDidChange),
            name: .appAppearanceDidChange,
            object: nil
        )
    }

    @available(*, unavailable, message: "use init(repository:)")
    required init?(coder _: NSCoder) {
        nil
    }

    // MARK: - Actions

    @objc
    func refreshChanges(_: Any?) {
        refresh()
    }

    // Return, Enter and Command-D
    @objc
    func openSelectedChange(_: Any?) {
        openItem(atRow: outlineView.selectedRow)
    }

    // the double click, clickedRow is meaningful only while this action runs
    @objc
    func openClickedChange(_: Any?) {
        openItem(atRow: outlineView.clickedRow >= 0 ? outlineView.clickedRow : outlineView.selectedRow)
    }

    @objc
    func expandAllGroups(_: Any?) {
        outlineView.expandItem(nil, expandChildren: true)
    }

    @objc
    func collapseAllGroups(_: Any?) {
        outlineView.collapseItem(nil, collapseChildren: true)
    }

    // the scheme colors have been reloaded for the new appearance
    @objc
    func appAppearanceDidChange(_: Notification) {
        outlineView.reloadData()
    }

    // MARK: - NSWindowDelegate

    // files are edited and saved from the comparison windows, coming back here must show the new state
    func windowDidBecomeKey(_: Notification) {
        refresh()
    }

    // every window installs its own menus when it becomes main, this one uses the standard menus
    func windowDidBecomeMain(_: Notification) {
        MainMenuBuilder.switchToStandardMenus()
    }

    func windowWillClose(_: Notification) {
        refreshTask?.cancel()
        removeAllChildDocuments()
        headCopies.removeAll()
        headFiles.removeAll()
        RepositoryOpener.didClose(self)
    }

    // MARK: - Private

    private func refresh() {
        refreshTask?.cancel()
        refreshTask = Task {
            do {
                let status = try await repository.status()
                guard !Task.isCancelled else {
                    return
                }

                show(status)
            } catch {
                guard !Task.isCancelled, let window else {
                    return
                }

                NSAlert(error: error).beginSheetModal(for: window, completionHandler: nil)
            }
        }
    }

    private func show(_ status: GitStatus) {
        showChanges(status.changes)

        emptyLabel.isHidden = !changes.isEmpty

        let branch = status.branch ?? String(localized: "detached HEAD")
        statusLabel.stringValue = String(localized: "\(branch) — \(changes.count) changed files")
    }

    // applies the current sort order to the files already listed, git is not called again
    func sortChanges() {
        showChanges(changes)
    }

    // the selected file stays selected
    private func showChanges(_ newChanges: [GitChange]) {
        let selectedPath = selectedChangeIndex.map { changes[$0].path }

        groups = RepositoryChangeGroup.groups(
            from: newChanges,
            sortedBy: CommonPrefs.shared.repositorySortOrder
        )
        changeItems = groups.flatMap(\.items)
        changes = changeItems.map(\.change)

        outlineView.reloadData()
        for group in groups where !collapsedGroups.contains(group.kind) {
            outlineView.expandItem(group)
        }

        if let selectedPath, let index = changes.firstIndex(where: { $0.path == selectedPath }) {
            selectChange(at: index)
        }
    }

    // a group row opens or closes the group, a file row opens its comparison
    private func openItem(atRow row: Int) {
        let item = outlineView.item(atRow: row)

        if let group = item as? RepositoryChangeGroup {
            if outlineView.isItemExpanded(group) {
                outlineView.collapseItem(group)
            } else {
                outlineView.expandItem(group)
            }
        } else if let changeItem = item as? RepositoryChangeItem {
            open(changeItem.change)
        }
    }

    private func open(_ change: GitChange) {
        Task {
            do {
                var headURL: URL?
                if let headPath = change.headPath {
                    let data = try await repository.headContent(of: headPath)
                    headURL = try storeHeadCopy(data, headPath: headPath, change: change)
                }

                let document = try ComparisonDocumentController.shared.openGitDiff(
                    headURL: headURL,
                    workingURL: workingURL(of: change)
                )
                if let document {
                    addChildDocument(document)
                }
            } catch {
                guard let window else {
                    return
                }

                NSAlert(error: error).beginSheetModal(for: window, completionHandler: nil)
            }
        }
    }

    func storeHeadCopy(_ data: Data, headPath: String, change: GitChange) throws -> URL {
        let url = try headFiles.write(data, path: headPath)
        headCopies[url.standardizingPath] = change.path

        return url
    }

    func workingURL(of change: GitChange) -> URL? {
        change.hasWorkingFile ? repository.workingFileURL(of: change.path) : nil
    }
}

// MARK: - View creation

extension RepositoryWindowController {
    private static func createWindow() -> NSWindow {
        let window = NSWindow(
            contentRect: NSRect(origin: .zero, size: initialSize),
            styleMask: [.titled, .closable, .miniaturizable, .resizable],
            backing: .buffered,
            defer: false
        )
        window.minSize = minimumSize
        window.isReleasedWhenClosed = false
        // at launch the app shows the chooser dialog, nothing is reopened
        window.isRestorable = false
        window.center()

        return window
    }

    private func setupViews() {
        guard let contentView = window?.contentView else {
            return
        }

        contentView.addSubview(sideBar)
        contentView.addSubview(scrollView)
        contentView.addSubview(statusLabel)
        contentView.addSubview(emptyLabel)

        NSLayoutConstraint.activate([
            sideBar.topAnchor.constraint(equalTo: contentView.topAnchor, constant: Self.barPadding),
            sideBar.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            sideBar.widthAnchor.constraint(equalToConstant: Self.sideBarWidth),

            scrollView.topAnchor.constraint(equalTo: contentView.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: sideBar.trailingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),

            statusLabel.topAnchor.constraint(equalTo: scrollView.bottomAnchor, constant: Self.barPadding),
            statusLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: Self.barPadding),
            statusLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -Self.barPadding),
            statusLabel.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -Self.barPadding),

            emptyLabel.centerXAnchor.constraint(equalTo: scrollView.centerXAnchor),
            emptyLabel.centerYAnchor.constraint(equalTo: scrollView.centerYAnchor),
        ])
    }

    private func createOutlineView() -> RepositoryOutlineView {
        let view = RepositoryOutlineView()
        view.style = .inset
        view.allowsMultipleSelection = false
        view.rowHeight = Self.rowHeight
        view.dataSource = self
        view.delegate = self
        view.target = self
        view.doubleAction = #selector(openClickedChange)
        view.openAction = #selector(openSelectedChange)

        // only changed files are listed, the name and its folder are enough
        view.headerView = nil
        let pathColumn = NSTableColumn(identifier: .pathColumn)
        pathColumn.resizingMask = .autoresizingMask
        view.addTableColumn(pathColumn)
        view.outlineTableColumn = pathColumn
        view.autoresizesOutlineColumn = false

        return view
    }

    private func createScrollView() -> NSScrollView {
        let view = NSScrollView()
        view.documentView = outlineView
        view.hasVerticalScroller = true
        view.autohidesScrollers = true
        view.translatesAutoresizingMaskIntoConstraints = false

        return view
    }

    // the vertical tool strip on the left, as IntelliJ shows it beside the local changes
    private func createSideBar() -> NSStackView {
        let buttons = [
            createSideBarButton(
                symbol: .expand,
                toolTip: String(localized: "Expand All"),
                action: #selector(expandAllGroups)
            ),
            createSideBarButton(
                symbol: .collapse,
                toolTip: String(localized: "Collapse All"),
                action: #selector(collapseAllGroups)
            ),
            createSideBarButton(
                symbol: .sort,
                toolTip: String(localized: "Sort By"),
                action: #selector(showSortMenu)
            ),
        ]
        let view = NSStackView(views: buttons)
        view.orientation = .vertical
        view.alignment = .centerX
        view.spacing = Self.sideBarSpacing
        view.translatesAutoresizingMaskIntoConstraints = false

        return view
    }

    private func createSideBarButton(symbol: VDSymbol.Toolbar, toolTip: String, action: Selector) -> NSButton {
        let configuration = NSImage.SymbolConfiguration(pointSize: Self.sideBarIconSize, weight: .regular)
        let image = symbol.image(accessibilityDescription: toolTip).withSymbolConfiguration(configuration)
        let button = NSButton(
            image: image ?? symbol.image(accessibilityDescription: toolTip),
            target: self,
            action: action
        )
        button.isBordered = false
        button.toolTip = toolTip
        button.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            button.widthAnchor.constraint(equalToConstant: Self.sideBarButtonSize),
            button.heightAnchor.constraint(equalToConstant: Self.sideBarButtonSize),
        ])

        return button
    }

    private func createStatusLabel() -> NSTextField {
        let view = NSTextField(labelWithString: "")
        view.textColor = .secondaryLabelColor
        view.lineBreakMode = .byTruncatingTail
        view.translatesAutoresizingMaskIntoConstraints = false

        return view
    }

    private func createEmptyLabel() -> NSTextField {
        let view = NSTextField(labelWithString: String(localized: "No changes in the working tree"))
        view.textColor = .secondaryLabelColor
        view.isHidden = true
        view.translatesAutoresizingMaskIntoConstraints = false

        return view
    }
}

private extension NSUserInterfaceItemIdentifier {
    static let pathColumn = Self("path")
}
