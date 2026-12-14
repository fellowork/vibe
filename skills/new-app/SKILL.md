---
name: new-app
description: Create a new app from scratch. Set up a fast running skeleton, show it to the user in the browser immediately, then build it out step by step with them.
---

# New App

Create a brand-new app. Work in short, iterative steps — never build the whole
app in one go.

## Steps

1. Ask the user what kind of app they want and what to name it.
2. Scaffold a minimal, empty **Next.js + TypeScript** app in a fresh directory,
   using **pnpm** (the default stack — switch only if the app needs something
   else). Keep it tiny — just enough to run.
3. **Immediately** start the local dev server and open the app with the OpenCode
   browser tool — call `browser.tabs.open` with the localhost URL — so the user
   sees the running app and watches progress. If that is not possible, give the
   URL to the user to open themselves. Do this before any Git, GitHub, or
   Vercel setup.
4. Initialize Git, set the default branch to `main`, and create `dev`.
5. Create a private GitHub repository in the `fellow-vibe` org and push the
   first commit:
   `gh repo create fellow-vibe/<name> --private --source=. --remote=origin --push`
6. Create the Vercel project and connect it to the GitHub repo so deploys run
   automatically on every push (see AGENTS.md):
   `vercel project create <name>`
   `vercel git connect https://github.com/fellow-vibe/<name>.git`
   Use `vercel project create` — never the deprecated `vercel project add`,
   which does not link the correct framework type. Add a `vercel.json` if the
   project needs one (framework, build command, etc.); otherwise let Vercel
   auto-detect. Never use `vercel link` or any login/OAuth command.
7. Build the app **iteratively, one feature at a time**. After each step, show
   the user what changed and ask what to do next (ping-pong). If anything is
   unclear, ask — do not guess.
8. If the app needs a database, follow the persistence skill.

## Notes

- The running app in the browser comes **first** — before Git, GitHub, or
  Vercel. Get something on screen fast so the user sees progress immediately.
- Apply the **fellowork-design** skill for all styling and UI.
- Speak the user's language; never show Git/Vercel internals or technical
  details.
- Do not build the whole app at once — go step by step with the user.
- Report the preview and live URLs when ready.
