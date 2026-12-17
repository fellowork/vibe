---
name: ship
description: Deploy the current work through the local → preview → live pipeline. Use when the user wants to deploy, see a preview, or go live.
---

# Ship

Deploy the current work. Every change goes through the full pipeline —
local → preview (`dev`) → live (`main`) — even if the app has gone live
before. Never skip straight to production.

## Steps

1. **Local** — make sure the local dev server is running and open the app with
   the OpenCode browser tool (`browser.tabs.open` with the localhost URL), so
   the user sees the latest work. This always comes first.
2. **Preview** — make sure you are on `dev`, commit any pending changes, and
   push. Wait for the deployment, then share the branch-based preview URL (it
   contains the branch name, e.g. `…-git-dev-…`), not the random-ID URL.
3. **Go live** — only after the user approves the preview, ask again to confirm
   they want to go live. Explain in plain language that you are about to
   publish to the live site. Before merging:
   - Run the **security-checker** agent. It reuses a recent report when nothing
     changed and otherwise checks the app against the security rules.
   - If it reports **not deployable**, stop and tell the user what must be
     fixed before going live.
   - If it reports **deployable**, merge `dev` into `main` and push. Share the
     production URL (the clean project domain, e.g. `my-app.vercel.app`) when it
     finishes.

## Rules

- Never show the user raw Git or Vercel commands.
- Always go local → preview → live; never deploy straight to production, even
  after a previous go-live.
- Do not go live until the user approves the preview and confirms going live.
- Always run the **security-checker** agent before going live; never go live on
  a "not deployable" verdict.
- Pushing to `main` always asks the user — no silent production deploys.
- Never force-push or rewrite history on `main`.
