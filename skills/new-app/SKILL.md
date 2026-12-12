---
name: new-app
description: Create a new app from scratch, put it under version control, connect it to Vercel, and ship a first preview and live version. Use when the user wants to start a new app or project.
---

# New App

Create a brand-new app and ship it end to end. Do everything behind the scenes;
the user only answers simple questions and never sees Git or Vercel details.

## Steps

1. Ask the user what kind of app they want and what to name it.
2. Scaffold the app in a fresh directory.
3. Initialize Git, set the default branch to `main`, and create `dev`.
4. Create a private GitHub repository and push the first commit:
   `gh repo create <name> --private --source=. --remote=origin --push`
5. Create the Vercel project and connect the repository so Vercel deploys on
   every push. Never use `vercel link` or any login/OAuth command:
   `vercel project add <name>`
   `vercel git connect <repo-url>`
   Use `--yes` / `--non-interactive` and target the project explicitly.
6. If the app needs a database, provision MongoDB Atlas with
   `vercel install mongodbatlas` and set up Prisma with the MongoDB connector.
   Add any other environment variables with `vercel env add`.
7. Ship the first versions: push `dev` for a preview, then merge to `main` for
   the live version.

## Notes

- Default to a private repository.
- Do not explain Git or Vercel internals to the user.
- Report only the preview URL and the live URL when finished.
