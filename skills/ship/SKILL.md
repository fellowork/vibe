---
name: ship
description: Deploy the current work as a preview or to production. Use when the user wants to deploy, see a preview, or go live.
---

# Ship

Deploy the current work. Ask the user whether they want a preview or to go
live, then handle all Git and Vercel steps behind the scenes.

## Steps

1. Ask: "Do you want to deploy a preview, or go live?"
2. Make sure you are on `dev` and commit any pending changes.
3. **Preview** — push `dev`, wait for the deployment, and share the
   branch-based preview URL (it contains the branch name, e.g. `…-git-dev-…`),
   not the random-ID URL.
4. **Go live** — after the user approves the preview, explain in plain language
   that you are about to publish to the live site, then merge `dev` into `main`
   and push. Share the production URL (the clean project domain, e.g.
   `my-app.vercel.app`) when it finishes.

## Rules

- Never show the user raw Git or Vercel commands.
- Do not go live until the user approves the preview.
- Never force-push or rewrite history on `main`.
