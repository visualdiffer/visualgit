<p align="center">
    <img src="VisualGit/Resources/Images.xcassets/AppIcon.appiconset/AppIcon-256.png"
        height="130">
</p>
<p align="center">
        <img src="https://img.shields.io/badge/License-GPL3-blue?style=flat" />
        <img src="https://img.shields.io/badge/macOS-15.0+-orange?logo=apple&style=flat" />
        <img src="https://img.shields.io/badge/Swift-6.2-orange?logo=swift&logoColor=white&style=flat" />
</p>

# VisualGit

Lightweight macOS viewer for Git local changes: browse modified files in a clean list and diff them side by side.

## Overview
**VisualGit** is a macOS application designed to **review the local changes of a Git repository** quickly and without distractions.
Instead of a full Git client, it shows only what you need before a commit: the list of changed files and a clear side-by-side diff of each one against `HEAD`.
It is built on the file comparison engine of [VisualDiffer](https://github.com/visualdiffer/visualdiffer).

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
> VisualGit is at an early stage of development and no release is available yet.
> It reuses code from VisualDiffer, but regressions or new bugs are possible.

> [!NOTE]
> The application is sandboxed: it can only access the repositories you explicitly choose.
>
> Git is not bundled with the app. VisualGit uses the `git` installed by the Xcode Command Line Tools, Xcode, or Homebrew.
> Because of the sandbox, your global Git configuration (for example `~/.gitconfig` and its global excludes) is not read.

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
