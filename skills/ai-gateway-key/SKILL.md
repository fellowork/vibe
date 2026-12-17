---
name: ai-gateway-key
description: Give an app access to Vercel AI Gateway — create its own per-app API key (named after the app), store it in the project's environment variables, and pull it locally. Use when an app needs AI or LLM features, or when a key must be created, rotated, or re-pulled.
---

# AI Gateway key

Set up a Vercel AI Gateway key so an app can call AI models. One key per app,
named after the app, stored as an environment variable — never committed.

## When

Use this when an app needs AI features (chat, text generation, structured
output, etc.). The `infrastructure-setup-agent` subagent normally creates the key during setup; use
this skill to create it yourself (e.g. for an existing app), to check it, or to
rotate it.

## Create the key and store it

Run this as a single command so the key is captured and stored without being
printed or written to shell history:

```bash
KEY="$(vercel ai-gateway api-keys create --name "vibe-<name>" | head -n 1)" \
  && printf '%s' "$KEY" | vercel env add AI_GATEWAY_API_KEY \
       --project <name> --environment production,preview,development --sensitive
```

- `vibe-<name>` — the key name; replace `<name>` with the app name so the key
  is clearly tied to its app.
- `--sensitive` stores the value as a Secret (hidden, not readable back).
- All three environments get the key: `production` and `preview` for
  deployments, `development` so `vercel env pull` provides it locally.
- If the project already has `AI_GATEWAY_API_KEY`, reuse it — do not create a
  second key. Check first with:
  `vercel env ls --project <name> --json | grep AI_GATEWAY_API_KEY`.
- If `api-keys create` reports "No team selected", find the team with
  `vercel teams ls` and add `--scope <team-id>` to the create command.

## Make it available locally

Pull the environment variables into the app's `.env.local` (gitignored):

```bash
vercel env pull .env.local --yes --project <name>
```

Run this before starting the local dev server so `AI_GATEWAY_API_KEY` is set.
Re-run it whenever the token or a secret changes.

## Use it in the app

The app reads `AI_GATEWAY_API_KEY` and calls models through the gateway. With
the AI SDK, use plain `provider/model` strings (the SDK authenticates with
`AI_GATEWAY_API_KEY` automatically):

```ts
import { generateText } from 'ai';

const { text } = await generateText({
  model: 'anthropic/claude-sonnet-5.5', // any live "provider/model" from /v1/models
  prompt: 'Hello',
});
```

Do not hardcode the key. Keep it in Vercel environment variables (and
`.env.local` for local work only). Never print, echo, or commit the key.

## Notes

- Only create or revoke a key when the app actually needs AI or when the user
  asks — each key can spend credits.
- `vercel ai-gateway api-keys revoke <id> --yes` deletes a key; it asks for
  confirmation and is for removing a key, not for setup.
- Prefer the CLI for everything here; do not use the Vercel REST API.
