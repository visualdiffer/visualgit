# FAQ

## Which git does VisualGit use?

By default the one installed by the Xcode Command Line Tools or, when they are missing, by Xcode.
The version in use is shown at the bottom of the *Open Git Repository* window, move the mouse over it to see the path.

If you have neither, install the Command Line Tools:

```bash
xcode-select --install
```

## Why can't I choose the Homebrew git in the settings?

VisualGit is sandboxed: macOS allows it to run the Apple `git`, but not executables installed elsewhere,
even when you choose them in the open panel.
A script placed in the application scripts folder runs outside the sandbox, so it can start any `git`.

## How can I use another git, such as the Homebrew one?

1. Open *Settings → General* and click *Open Script Folder* in the *Git Executable* box.
2. Create a text file in that folder, for example `brew.sh`, with one of the examples below.
3. Make the script executable: type `chmod +x ` in the Terminal, drag the file onto the window, and press Return.
4. Click *Choose...* in the *Git Executable* box and select the script. It must stay in that folder, elsewhere
   it would run inside the sandbox and would not find `git`.

The version shown in the *Open Git Repository* window is now the one of the new `git`.
Repositories that are already open keep using the previous `git` until you close and reopen them.

### Homebrew

```sh
#!/bin/sh
export GIT_TERMINAL_PROMPT=0

# Apple silicon, then Intel
for git in /opt/homebrew/bin/git /usr/local/bin/git
do
    [ -x "$git" ] && exec "$git" "$@"
done

echo "Homebrew git not found" >&2
exit 1
```

### Any other git

Replace the path with the one of your `git`, for example `/opt/local/bin/git` for MacPorts.

```sh
#!/bin/sh
export GIT_TERMINAL_PROMPT=0

exec "/path/to/git" "$@"
```

The script must pass all its arguments to `git` with `"$@"` and must not print anything else,
VisualGit reads its output.

## How do I go back to the default git?

Click *Reset* in *Settings → General*, in the *Git Executable* box.

## Is my global Git configuration read?

Not with the default `git`: the sandbox hides `~/.gitconfig` and its global excludes.
It is read when `git` is started by a script, because the script runs outside the sandbox.
