## 🛠️ Build

### Requirements

- **Xcode 16 or later.** The project uses file system synchronized groups (`objectVersion = 77`),
  so earlier versions of Xcode cannot open it.
- [Homebrew](https://brew.sh), used to install the tools below.
- The app targets macOS 15.0 and later.
- A `git` binary from the Xcode Command Line Tools, Xcode, or Homebrew, used at runtime.

Install the tools needed to lint the project:

```bash
brew install swiftformat \
 swiftlint
```

### Get the sources

Clone the repository and open `VisualGit.xcodeproj` in Xcode:

```bash
git clone https://github.com/visualdiffer/visualgit.git

cd visualgit
open VisualGit.xcodeproj
```

To build from the shell:

```bash
xcodebuild -project VisualGit.xcodeproj -scheme VisualGit -configuration Debug build
```

## 👥 Contributing

Contributions, issues, and feature requests are welcome!

1. Fork the repository
2. Create a new branch (`feat/xyz` or `fix/abc`)
3. Apply your modifications
4. Run `swiftformat VisualGit/Sources` and `swiftlint lint VisualGit/Sources`
5. Commit your changes with clear messages
6. Open a pull request describing your update

The code under `VisualGit/Sources/SharedKit` and `VisualGit/Sources/SharedUI` is shared with
VisualDiffer: keep it identical in both projects.

⚠️ Please follow the existing code style.
