# Vibe

Set up your Mac for vibecoding in one command.

Open **Terminal** and paste this:

```sh
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/fellowork/vibe/main/install.sh)"
```

## What it does

It sets everything up for you automatically, so you don't have to install or configure anything by hand:

- **Developer tools** — Git, Node.js, and pnpm.
- **Vercel and GitHub** — the command-line tools to deploy your projects and work with GitHub from the terminal.
- **OpenCode** — your AI coding assistant, installed and signed in with your AI models so it's ready to use right away.
- **Your accounts** — it connects your AI and developer accounts using the code you paste in, so everything just works together.
- **Git identity** — it sets your name and email so your commits are attributed to you.

## Running it

You'll be asked for your name and email (for Git), and to paste your connection code. Along the way it will ask you to confirm a few times — just press `y` or Enter. It might take a while, but that's it.

> If it needs to install the Xcode Command Line Tools, that download can take a while — just let it finish.
