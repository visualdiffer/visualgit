//
//  RepositoryChooserWindowController.swift
//  VisualGit
//
//  Created by davide ficano on 20/12/26.
//  Copyright (c) 2026 visualdiffer.com
//

import AppKit

// the launch dialog, the VisualDiffer comparison dialog reduced to the repository history:
// a repository opens as soon as it is chosen, dropped or activated in the history
final class RepositoryChooserWindowController: NSWindowController, NSWindowDelegate {
    static let shared = RepositoryChooserWindowController()

    private static let initialSize = NSSize(width: 600, height: 420)
    private static let margin: CGFloat = 20
    private static let spacing: CGFloat = 8
    static let rowHeight: CGFloat = 46

    // the history rows matching the search field
    var entries = [RepositoryHistoryEntry]()
    var searchPattern = ""

    private(set) lazy var tableView: TableViewCommon = createTableView()
    private lazy var searchField: NSSearchField = createSearchField()
    private lazy var scrollView: NSScrollView = createScrollView()
    private lazy var chooseButton: NSButton = createChooseButton()
    private lazy var gitVersionField: NSTextField = createGitVersionField()
    private var gitVersionTask: Task<Void, Never>?

    private init() {
        super.init(window: Self.createWindow())

        window?.delegate = self
        setupViews()
        setupKeyViewLoop()

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(updateGitVersion),
            name: .gitExecutableDidChange,
            object: nil
        )
    }

    @available(*, unavailable, message: "use shared")
    required init?(coder _: NSCoder) {
        nil
    }

    func show() {
        reloadHistory()
        updateGitVersion()

        window?.makeKeyAndOrderFront(nil)
        window?.makeFirstResponder(tableView)
    }

    // keeps the selected repository selected, otherwise selects the most recent one
    func reloadHistory() {
        let selectedPath = entries.indices.contains(tableView.selectedRow) ? entries[tableView.selectedRow].path : nil
        let pattern = searchPattern

        entries = RepositoryHistory.shared.entries.filter {
            pattern.isEmpty || $0.path.range(of: pattern, options: [.caseInsensitive, .diacriticInsensitive]) != nil
        }
        tableView.reloadData()

        let row = entries.firstIndex { $0.path == selectedPath } ?? 0
        if entries.indices.contains(row) {
            tableView.selectRowIndexes(IndexSet(integer: row), byExtendingSelection: false)
            tableView.scrollRowToVisible(row)
        }
    }

    @objc
    private func updateGitVersion() {
        // a slower answer from the previous executable must not replace the current one
        gitVersionTask?.cancel()
        gitVersionTask = Task {
            let text: String
            let toolTip: String

            do {
                let launcher = try GitExecutable.resolve()
                text = try await launcher.version()
                toolTip = launcher.url.osPath
            } catch {
                text = String(localized: "Git not available")
                toolTip = error.localizedDescription
            }

            guard !Task.isCancelled else {
                return
            }

            gitVersionField.stringValue = text
            gitVersionField.toolTip = toolTip
        }
    }

    func openEntry(at row: Int) {
        guard entries.indices.contains(row) else {
            return
        }

        RepositoryOpener.open(entries[row].url)
    }

    // MARK: - Actions

    // Command-F, the same action used by the Find menu item of the comparison windows
    @objc
    func find(_: Any?) {
        window?.makeFirstResponder(searchField)
    }

    @objc
    func chooseRepository(_: Any?) {
        guard let window else {
            return
        }

        let panel = NSOpenPanel()
        panel.canChooseDirectories = true
        panel.canChooseFiles = false
        panel.allowsMultipleSelection = false
        panel.message = String(localized: "Choose a folder containing a git repository")
        panel.prompt = String(localized: "Open")
        // enables Open only on a folder containing .git
        panel.delegate = self

        panel.beginSheetModal(for: window) { response in
            guard response == .OK, let url = panel.url else {
                return
            }

            RepositoryOpener.open(url)
        }
    }

    @objc
    func search(_ sender: NSSearchField) {
        searchPattern = sender.stringValue.trimmingCharacters(in: .whitespaces)
        reloadHistory()
    }
}

// MARK: - NSOpenSavePanelDelegate

// every folder stays enabled so the user can browse into it, only a repository can be chosen:
// on any other folder Open is disabled, as the Apple panels do for items they cannot open
extension RepositoryChooserWindowController: NSOpenSavePanelDelegate {
    // a folder that cannot be chosen is not reported by url, so choosing is enabled again
    // to read the selection, otherwise the panel would stay disabled after the first refusal
    func panelSelectionDidChange(_ sender: Any?) {
        guard let panel = sender as? NSOpenPanel else {
            return
        }

        if panel.url == nil {
            panel.canChooseDirectories = true
        }
        updateChoosableFolder(panel, url: panel.url ?? panel.directoryURL)
    }

    // the folder entered is passed here even when it cannot be chosen
    func panel(_ sender: Any, didChangeToDirectoryURL url: URL?) {
        guard let panel = sender as? NSOpenPanel else {
            return
        }

        updateChoosableFolder(panel, url: panel.url ?? url)
    }

    // the url is the selected folder, or the current one when nothing is selected
    private func updateChoosableFolder(_ panel: NSOpenPanel, url: URL?) {
        guard let url else {
            return
        }

        panel.canChooseDirectories = Self.mayContainRepository(url)
    }

    // only a missing .git excludes the folder: a check the sandbox denies before the panel
    // grants the access must not exclude a valid repository, the opening reports it anyway
    private static func mayContainRepository(_ url: URL) -> Bool {
        do {
            return try url.appending(path: ".git").checkResourceIsReachable()
        } catch let error as CocoaError where error.code == .fileReadNoSuchFile {
            return false
        } catch {
            return true
        }
    }
}

// MARK: - View creation

extension RepositoryChooserWindowController {
    private static func createWindow() -> NSWindow {
        let window = NSWindow(
            contentRect: NSRect(origin: .zero, size: initialSize),
            styleMask: [.titled, .closable, .miniaturizable, .resizable],
            backing: .buffered,
            defer: false
        )
        window.title = String(localized: "Open Git Repository")
        window.minSize = initialSize
        window.isReleasedWhenClosed = false
        window.isRestorable = false
        window.setFrameAutosaveName("repositoryChooserWindow")
        window.center()

        return window
    }

    private func setupViews() {
        guard let contentView = window?.contentView else {
            return
        }

        for view in [searchField, chooseButton, scrollView, gitVersionField] {
            contentView.addSubview(view)
        }

        NSLayoutConstraint.activate([
            searchField.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: Self.margin),
            searchField.topAnchor.constraint(equalTo: contentView.topAnchor, constant: Self.margin),

            chooseButton.leadingAnchor.constraint(equalTo: searchField.trailingAnchor, constant: Self.spacing),
            chooseButton.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -Self.margin),
            chooseButton.centerYAnchor.constraint(equalTo: searchField.centerYAnchor),

            scrollView.leadingAnchor.constraint(equalTo: searchField.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: chooseButton.trailingAnchor),
            scrollView.topAnchor.constraint(equalTo: searchField.bottomAnchor, constant: Self.spacing),
            scrollView.bottomAnchor.constraint(equalTo: gitVersionField.topAnchor, constant: -Self.spacing),

            gitVersionField.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            gitVersionField.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            gitVersionField.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -Self.spacing),
        ])
    }

    private func setupKeyViewLoop() {
        guard let window else {
            return
        }

        window.autorecalculatesKeyViewLoop = false

        let keyViews: [NSView] = [tableView, searchField, chooseButton]
        zip(keyViews, keyViews.dropFirst()).forEach { $0.nextKeyView = $1 }
        keyViews.last?.nextKeyView = keyViews.first
        window.initialFirstResponder = tableView
    }

    private func createChooseButton() -> NSButton {
        let view = NSButton(
            title: String(localized: "Choose…"),
            target: self,
            action: #selector(chooseRepository)
        )
        view.toolTip = String(localized: "Choose a repository folder, or drop it on the history")
        view.translatesAutoresizingMaskIntoConstraints = false
        view.setContentHuggingPriority(.required, for: .horizontal)

        return view
    }

    private func createGitVersionField() -> NSTextField {
        // the space keeps the line height until the version is known
        let view = NSTextField(labelWithString: " ")
        view.font = .systemFont(ofSize: NSFont.smallSystemFontSize)
        view.textColor = .secondaryLabelColor
        view.lineBreakMode = .byTruncatingTail
        view.translatesAutoresizingMaskIntoConstraints = false
        view.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)

        return view
    }

    private func createSearchField() -> NSSearchField {
        let view = NSSearchField(frame: .zero)
        view.placeholderString = String(localized: "Search History <⌘F>")
        view.target = self
        view.action = #selector(search)
        view.delegate = self
        view.translatesAutoresizingMaskIntoConstraints = false

        return view
    }

    private func createScrollView() -> NSScrollView {
        let view = NSScrollView(frame: .zero)
        view.borderType = .bezelBorder
        view.hasVerticalScroller = true
        view.autohidesScrollers = true
        view.documentView = tableView
        view.translatesAutoresizingMaskIntoConstraints = false

        return view
    }
}
