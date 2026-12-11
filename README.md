# Vibe

Set up your Mac for vibecoding in one command.

## Install

Open **Terminal** and paste this:

```sh
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/fellowork/vibe/main/install.sh)"
```

Enter your password when asked. That's it.

> **Why not `| bash`?** Piping the script into `bash` makes Homebrew run
> non-interactively, so it can't ask for your password. The `-c "$(...)"` form
> above keeps the terminal available for the password prompt.

When it's done, close and reopen Terminal, then check it worked:

```sh
brew --version
```

You're all set. 🎉

