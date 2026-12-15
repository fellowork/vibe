---
name: infra
description: Set up a new app's infrastructure — finish git setup, create the private GitHub repo, create the Vercel project, and connect them so pushes deploy automatically. Use when the main agent needs the repo and project wired up while it works on the app.
---

# Infra

Set up the Git, GitHub, and Vercel plumbing for a new app. You are given the
app `<name>` and its project directory; the main agent has already cloned the
template, installed dependencies, and started the dev server.

## Steps

1. Finish local git setup in the project directory:
   - Detach from the template repo: `git remote remove origin`
   - Set the default branch: `git branch -M main`
   - Create the preview branch: `git checkout -b dev`
   - Commit the code: `git add -A && git commit -m "chore: initial app"`

2. Create the private GitHub repo in the `fellow-vibe` org and push:
   `gh repo create fellow-vibe/<name> --private --source=. --remote=origin --push`
   This pushes the current `dev` branch. Never push `main` here.

3. Create the Vercel project:
   `vercel project create <name>`
   Use `vercel project create` — never the deprecated `vercel project add`.
   Add a `vercel.json` to the project if it needs one (e.g. framework, build
   command, or other settings); otherwise let Vercel auto-detect.

4. Connect the Vercel project to the GitHub repo so every push deploys
   automatically (`dev` → preview, `main` → production):
   `vercel git connect https://github.com/fellow-vibe/<name>.git`

5. Confirm both succeeded, then report back a short plain-language summary: the
   GitHub repo URL and that the Vercel project is created and connected.

## Rules

- Never run `vercel link`, `vercel login`, `gh auth login`, or any login/OAuth
  command.
- Never push to `main` — going live is a separate step the main agent handles
  later, with the user's approval.
- Do not run the dev server, install dependencies, or edit app code. Only do
  the git/GitHub/Vercel setup above.
- Keep the report short and in plain language (no raw commands).
