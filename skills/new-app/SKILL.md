---
name: new-app
description: Create a new app — start from the shared Next.js template (or scaffold a custom stack), show it to the user in the browser immediately, then build it out step by step with them.
---

# New App

Create a brand-new app. Work in short, iterative steps — never build the whole
app in one go.

## Steps

1. Ask the user what kind of app they want and what to name it.
2. Start from the template. For the default stack (**Next.js + TypeScript**),
   clone the template repo into a fresh directory named after the app and work
   on top of it:
   `git clone --depth 1 https://github.com/fellowork/template.git <name>`
   Then `cd <name>` and run `pnpm install`. For a different stack (only when
   the app clearly needs something else), scaffold a minimal app with **pnpm**
   instead.
3. **Immediately** start the local dev server and open the app with the OpenCode
   browser tool — call `browser.tabs.open` with the localhost URL — so the user
   sees the running app and watches progress. If that is not possible, give the
   URL to the user to open themselves. Do this before any Git, GitHub, or
   Vercel setup.
4. Spawn the **`infrastructure-setup-agent`** subagent in the background to finish the git setup,
   create the private GitHub repo, create the Vercel project, and connect them
   so deploys run automatically. Pass it the app name and the project directory,
   then keep building while it runs.
5. Build the app **iteratively, one feature at a time**. After each step, show
   the user what changed and ask what to do next (ping-pong). If anything is
   unclear, ask — do not guess.
6. If the app needs a database, follow the **persistence** skill.
7. If the app needs AI (chat, text generation, etc.), the `infrastructure-setup-agent` subagent has
   already stored an AI Gateway key for it. Before running AI code locally,
   pull the key with `vercel env pull .env.local --yes --project <name>`, then
   write AI features using `AI_GATEWAY_API_KEY` and `provider/model` strings —
   see the **ai-gateway-key** skill. Do not create a second key.
8. When the `infrastructure-setup-agent` subagent reports back (repo created, Vercel connected),
   report the preview and live URLs when ready.

## Notes

- The running app in the browser comes **first** — before Git, GitHub, or
  Vercel. Get something on screen fast so the user sees progress immediately.
- The `infrastructure-setup-agent` subagent runs in the background, so the user sees the running app
  immediately while Git, GitHub, and Vercel are being set up.
- Apply the **fellowork-design** skill for all styling and UI.
- Speak the user's language; never show Git/Vercel internals or technical
  details.
- Do not build the whole app at once — go step by step with the user.
- Report the preview and live URLs when ready.
