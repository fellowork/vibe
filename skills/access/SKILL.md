---
name: access
description: Decide who can open an app — a published app is public, add a simple admin login when there is sensitive data, and create shareable token links for other users. Use before going live and whenever the app holds sensitive data.
---

# Access

Every app you publish is a public website: anyone with the link can open it.
Decide with the user who should be able to see it, and add protection when it
matters.

## 1. Explain the default before going live

A published app is freely accessible by anyone with the link. Before the first
"go live", tell the user in plain language and ask whether that is fine. Never
publish something private without them knowing it will be public.

## 2. Add a simple admin login when needed

If the app holds **sensitive data** or is **more than a trivial read-only
page**, add at least a simple username/password login for the admin user.

- Store the admin password as a Vercel env var (e.g. `ADMIN_PASSWORD`) via
  `vercel env add` — never in code or the repository.
- Add a small login page. On submit, check the password and set an HTTP-only
  session cookie.
- Gate the app's pages and server actions on that cookie; redirect to the
  login page when it is missing.
- Keep it minimal: one admin user is enough unless the user asks for more.
  For real multi-user accounts, use a proper auth provider instead.

## 3. Create shareable token links for other users

When the admin wants to let other people in without a login, generate a
shareable link that carries a secret token.

- Generate a long random token (e.g. `crypto.randomBytes(24).toString("hex")`).
- Store the token in the database (see the **persistence** skill) and expose a
  route like `/view/<token>` that grants access when the token matches.
- Give the admin a small "copy link" button that creates new tokens and can
  revoke them.
- Anyone with the exact URL can open the page; anyone without it cannot. This
  is the accepted trade-off for simple sharing.

## Notes

- Keep the user-facing language plain: "anyone with the link can see this" vs
  "only people with the special link you share can see this".
- Never store passwords or tokens in the repository. Use Vercel env vars for
  the admin password and the database for share tokens.
- Ask the user which mode they want — public, admin-only, or shared-by-link —
  and set it up before going live.
