---
name: access
description: Decide who can open an app — a published app is public, and any app that writes data needs a username/password login, either alone or as an admin login plus shareable links. Use before going live and whenever the app stores data.
---

# Access

Every app you publish is a public website: anyone with the link can open it.
Decide with the user who should be able to see it, and add protection when it
matters.

## 1. Explain the default before going live

A published app is freely accessible by anyone with the link. Before the first
"go live", tell the user in plain language and ask whether that is fine. Never
publish something private without them knowing it will be public.

## 2. Two ways to secure access

Any app that writes data — to a database or any other source — must have at
least a username/password login. Offer the user one of these two ways:

### Option 1 — username/password login

The user picks a username and a password, and uses them to sign in — or shares
the credentials with other people who need access. This is the simplest option.

### Option 2 — admin login plus shareable links

An admin username/password for the owner, plus shareable links so the admin can
give other people access without handing out the login:

- The admin signs in with a username and password.
- The admin can create shareable links that carry a secret token (e.g.
  `/view/<token>`). Anyone with the exact link can open the page; anyone
  without it cannot.
- Provide a small "copy link" button that creates new tokens and can revoke
  them.

## 3. How to build it (both options)

- For the minimum username/password login, follow the **login** skill step by
  step; the points below are the essentials.
- Add a small login page. On submit, verify the username/password and set an
  HTTP-only session cookie.
- Gate the app's pages and server actions on that cookie; redirect to the login
  page when it is missing.
- **Always hash passwords before storing them** — never store a plaintext
  password. Use a secure hash (e.g. bcrypt, argon2, or Node's `crypto.scrypt`).
- If the credentials are kept in Vercel env vars (e.g. `ADMIN_USERNAME` and
  `ADMIN_PASSWORD_HASH`), store the **hash** there too, never the plaintext.
- Verify with a constant-time comparison on every login.
- For Option 2, generate a long random token (e.g.
  `crypto.randomBytes(24).toString("hex")`) and store it in the database (see
  the **persistence** skill).
- Keep it minimal: one shared username/password is enough unless the user asks
  for more. For real multi-user accounts, use a proper auth provider instead.

## Notes

- Keep the user-facing language plain: "anyone with the link can see this" vs
  "only people with the special link you share can see this".
- Always hash passwords before storing them — in code, in the database, or in
  Vercel env vars. Never store a plaintext password anywhere.
- Never store passwords or tokens in the repository. Use Vercel env vars for
  the credentials (hashed) and the database for share tokens.
- Ask the user which option they want — Option 1 (login only) or Option 2
  (admin login plus shareable links) — and set it up before going live.
