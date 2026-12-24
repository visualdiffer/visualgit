<p align="center">
    <img src="VisualGit/Resources/Images.xcassets/AppIcon.appiconset/AppIcon-256.png"
        height="130">
</p>
<p align="center">
        <img src="https://img.shields.io/badge/License-GPL3-blue?style=flat" />
        <img src="https://img.shields.io/badge/macOS-15.0+-orange?logo=apple&style=flat" />
        <img src="https://img.shields.io/badge/Swift-6.2-orange?logo=swift&logoColor=white&style=flat" />
        <img src="https://img.shields.io/github/v/release/visualdiffer/visualgit?label=Latest&color=e60bd7" />
        <img src="https://img.shields.io/github/downloads/visualdiffer/visualgit/latest/total.svg" />
        <img src="https://img.shields.io/github/downloads/visualdiffer/visualgit/total" />
</p>

# VisualGit

Lightweight macOS viewer for Git local changes: browse modified files in a clean list and diff them side by side.

## Overview
**VisualGit** is a macOS application designed to **review the local changes of a Git repository** quickly and without distractions.
Instead of a full Git client, it shows only what you need before a commit: the list of changed files and a clear side-by-side diff of each one against `HEAD`.
It is built on the file comparison engine of [VisualDiffer](https://github.com/visualdiffer/visualdiffer).

<p align="center">
    <img src="https://visualdiffer.com/visualgit/repo_files.png"
        alt="VisualGit window listing the local changes of a repository"
        width="720">
</p>

### Key Features
- 📋 **Local Changes list** — changed files are grouped into *Changes*, *Merge Conflicts*, and *Unversioned Files*, each with its file count, and every group can be collapsed.
- 🎨 **Readable at a glance** — file names are colored by status (modified, added, deleted, renamed, conflicted, unversioned) and followed by their dimmed path relative to the repository root.
- 🟩 **Side-by-side diff** — compare the working copy with the `HEAD` version line-by-line, including inline differences.
- ⏭️ **Fast navigation** — move to the next or previous changed file directly from the diff window, across groups.
- 🕘 **Repository history** — reopen recent repositories from a searchable list (⌘F).
- ⌨️ **Keyboard friendly** — open a diff with Return or ⌘D, expand or collapse all groups with ⌃+ and ⌃−.
- 🔒 **Read-only** — VisualGit never modifies your files or your repository.

---

## ⚡ Caveats

> [!WARNING]
> VisualGit is at an early stage of development.
> It reuses code from VisualDiffer, but regressions or new bugs are possible.

> [!NOTE]
> Git is not bundled with the app. VisualGit uses the `git` installed by the Xcode Command Line Tools or Xcode.
> Any other `git`, such as the Homebrew one, can be used through a script, see the [FAQ](FAQ.md#how-can-i-use-another-git-such-as-the-homebrew-one).
> Because of the sandbox, your global Git configuration (for example `~/.gitconfig` and its global excludes) is not read.

---

## 📦  Installation

> [!NOTE]
> The installed application:
>
> - is notarized
> - is sandboxed
>
> **Notarization** is Apple's automated security check for macOS apps.
>
> **Sandboxing** restricts what an app can access on your Mac, for example the application can only access the repositories you explicitly choose.

### From GitHub Releases

Download from [releases](https://github.com/visualdiffer/visualgit/releases/latest), unzip, and drag the app to Applications folder

### Updates

When the app launches, it automatically checks for updates and notifies the user when a new version is available.

---

## 🛠️ Build

See [Contributing](CONTRIBUTING.md)

---

## License

Released under the **GPL3 License**.
See [`LICENSE`](./LICENSE) for details.

---

## Acknowledgments

VisualGit was born from the need to review local changes quickly, without opening a full Git client.
It is based on [VisualDiffer](https://github.com/visualdiffer/visualdiffer) — thanks to all its contributors, testers, and users.
