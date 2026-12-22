## 🛠️ Build

### Requirements

- **Xcode 16 or later.** The project uses file system synchronized groups (`objectVersion = 77`),
  so earlier versions of Xcode cannot open it.
- [Homebrew](https://brew.sh), used to install the tools below.
- The app targets macOS 15.0 and later.
- A `git` binary from the Xcode Command Line Tools, Xcode, or Homebrew, used at runtime.

Install the tools needed to configure and lint the project:

```bash
brew install gnu-getopt \
 swiftformat \
 swiftlint
```

`gnu-getopt` is required by `./scripts/setup-local-env.sh`: the BSD `getopt` shipped with macOS does not
support long options.

### Get the sources

Clone the repository and generate the local configuration files:

```bash
git clone https://github.com/visualdiffer/visualgit.git

cd visualgit
./scripts/setup-local-env.sh
```

The script copies the `*-Template.xcconfig` files to the `*.local.xcconfig` ones that the build expects.
It never overwrites an existing file, so it is safe to run again.

Open `VisualGit.xcodeproj` in Xcode. With an empty `DEVELOPMENT_TEAM` in `Signing.local.xcconfig`
the app is signed ad-hoc.

To build from the shell:

```bash
xcodebuild -project VisualGit.xcodeproj -scheme VisualGit -configuration Debug build
```

## 👥 Contributing

Contributions, issues, and feature requests are welcome!

1. Fork the repository
2. Create a new branch (`feat/xyz` or `fix/abc`)
3. Apply your modifications
4. Run `./scripts/lint.sh` to apply `swiftformat` and `swiftlint`
5. Commit your changes with clear messages
6. Open a pull request describing your update

The code under `VisualGit/Sources/SharedKit` and `VisualGit/Sources/SharedUI` is shared with
VisualDiffer: keep it identical in both projects.

`./scripts/lint.sh` only formats the files you changed. Pass `a` to format the whole project, or `p` to
run [periphery](https://github.com/peripheryapp/periphery) instead and look for unused code.

⚠️ Please follow the existing code style.

Opening the project resolves the Sparkle package, the `Sparkle` scheme and configuration build the app
with the updater enabled (`SPARKLE_ENABLED`), the `VisualGit` scheme builds it without.

## Deployment

For internal use only — contributors can skip this section.

### 1. Prerequisites

Deployment relies on [fastlane](https://fastlane.tools/), updates are delivered with
[Sparkle](https://sparkle-project.org/). `./scripts/build.sh` uses
[fzf](https://github.com/junegunn/fzf) to pick the build profile.

```
cd visualgit
brew install fzf
bundle install
```

The gems are installed in `vendor/bundle` (see `.bundle/config`), never in the system Ruby.

#### VisualDiffer preset for `conventional-changelog`

```
git clone https://github.com/visualdiffer/conventional-changelog-visualdiffer.git
cd conventional-changelog-visualdiffer

npm install -g conventional-changelog
npm install -g $PWD
```

### 2. Setup

Run the admin script with the private config, passing its absolute path:

    ./scripts/setup-local-env.sh -m admin /absolute/path/to/visualgit-private/

### 3. Build

#### Automatic

Run `./scripts/build.sh` and select an entry from the list.
The list also offers *Create Changelog*, which only generates the release notes and exits.

#### Manual

`./scripts/build.sh` is a wrapper around the following `fastlane` command, one invocation per environment:

    bundle exec fastlane release --env <environment>

| Environment        | Purpose                                             |
|--------------------|-----------------------------------------------------|
| `local`            | Release build deployed on GitHub                    |
| `prerelease.local` | Pre-release testing build (also deployed on GitHub) |
| `sparkle.local`    | Sparkle build, does not upload the appcast          |
| `test.local`       | Build for [tart](https://tart.run/) or other VMs    |
