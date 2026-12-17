---
name: brevo
description: Send email, SMS, and WhatsApp messages with Brevo, and manage contacts, campaigns, and CRM data — through the official Node SDK and a BREVO_API_KEY. Use when the app needs to send email (especially HTML transactional email), SMS, or other Brevo messaging.
---

# Brevo

Brevo is a messaging and marketing platform. One account + one API key gives the
app email, SMS, WhatsApp, contacts, marketing campaigns, and CRM — all through
the official Node SDK.

## What Brevo can do (more than email)

- **Transactional email** — order confirmations, welcome mails, password resets.
- **Transactional SMS** and **WhatsApp** messages.
- **Contacts & lists** — manage and segment an audience.
- **Marketing campaigns** — email, SMS, and WhatsApp campaigns.
- **CRM** — companies, deals, tasks, notes, files.
- **Webhooks & custom events** — react to message activity and track user events.

The SDK exposes all of it under one client (`transactionalEmails`,
`transactionalSms`, `contacts`, `emailCampaigns`, `companies`, `deals`, …).

## The API key

- One key for the whole Brevo account, stored as `BREVO_API_KEY` (starts with
  `xkeysib-…`).
- It is provisioned like the other Vibe keys: it arrives through the connection
  string and lands in the environment. Do not create it yourself — read it from
  the environment.

## Provision it into the app

When the app needs Brevo, put the key into the project's Vercel environment and
pull it locally (same as the AI Gateway key):

```bash
printf '%s' "$BREVO_API_KEY" | vercel env add BREVO_API_KEY --project <name> --environment production,preview,development --sensitive
vercel env pull .env.local --yes --project <name>
```

Never write the key into the repository.

## Install the SDK

```bash
pnpm add @getbrevo/brevo
```

## Send a transactional email (main use case)

```ts
import { BrevoClient } from "@getbrevo/brevo";

const brevo = new BrevoClient({ apiKey: process.env.BREVO_API_KEY! });

await brevo.transactionalEmails.sendTransacEmail({
  sender: { name: "My App", email: "no-reply@example.com" },
  to: [{ email: "user@example.com", name: "User" }],
  subject: "Welcome!",
  htmlContent: renderWelcomeEmail(),   // see the html-email skill
  textContent: "Plain-text fallback…", // for clients that do not show HTML
});
```

- `htmlContent` is the pretty HTML version — generate it per the **html-email**
  skill.
- `textContent` is a plain-text fallback.
- The sender address must be a real, verified sender in Brevo before it can
  send.

## Error handling

Wrap sends in try/catch and act on the typed errors:

```ts
import { Brevo, BrevoError } from "@getbrevo/brevo";

try {
  await brevo.transactionalEmails.sendTransacEmail({ /* … */ });
} catch (err) {
  if (err instanceof Brevo.TooManyRequestsError) {
    // rate limited — the SDK also retries these automatically
  } else if (err instanceof BrevoError) {
    console.error(`Brevo error ${err.statusCode}:`, err.message);
  }
}
```

The SDK retries transient failures (408/429/5xx) automatically with backoff.

## Notes

- Keep the API key server-side only; never expose it to the browser.
- Generate the HTML with the **html-email** skill for best compatibility.
- Only send email the user asked for.
