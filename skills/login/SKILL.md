---
name: login
description: Add the minimum username/password login — a login page that checks a username and password against a hash stored in server-side environment variables. Use when an app writes or shows data and needs the simplest login.
---

# Login (minimum)

The simplest login for an app that needs protection: one username and password,
checked against a **password hash** stored in server-side environment variables.

## What to build

1. **Credentials in environment variables.** Two server-side env vars, for
   example `APP_USERNAME` and `APP_PASSWORD_HASH`. Store the **hash**, never the
   plaintext password.
2. **A hash.** Generate the hash once (see below) and put only the hash in the
   env var.
3. **A login page.** A small form (username + password) that posts to a server
   action or API route.
4. **Verification.** On submit, hash the entered password and compare it to the
   stored hash with a constant-time comparison; check the username matches.
5. **A session cookie.** On success, set an HTTP-only cookie.
6. **Gate the app.** Protect the pages and server actions on that cookie;
   redirect to the login page when it is missing.
7. **Logout.** Clear the cookie.

## Hashing and verification (Node.js)

Use a secure, slow hash. Node has `crypto.scrypt` built in — no extra package:

```ts
import { randomBytes, scryptSync, timingSafeEqual } from "node:crypto";

// Run once to create the hash you store in the env var:
export function hashPassword(password: string): string {
  const salt = randomBytes(16).toString("hex");
  const hash = scryptSync(password, salt, 64).toString("hex");
  return `${salt}:${hash}`;
}

// Compare on login:
export function verifyPassword(password: string, stored: string): boolean {
  const [salt, hash] = stored.split(":");
  const candidate = scryptSync(password, salt, 64);
  return timingSafeEqual(candidate, Buffer.from(hash, "hex"));
}
```

`bcrypt` or `argon2` are fine too — pick one and stay with it.

## Environment variables

- `APP_USERNAME` — the login name.
- `APP_PASSWORD_HASH` — the hashed password (never the plaintext).

Add them as Vercel environment variables (Secrets), and pull them locally with
`vercel env pull` (see the **env-vars** skill). Never put the password or hash
in the repository.

## Next step up: full accounts

When one shared login is not enough, use a proper auth provider:

- **Supabase Auth** (default) — `vercel install supabase` provisions the project
  and its environment variables automatically, so the user sets up nothing.
  Email/password first, social providers and SSO later.
- **Clerk** (alternative) — the native Vercel Marketplace auth provider, also
  quick to install from the dashboard/CLI.

Supabase is preferred because it also covers SSO (see the **security-checker**
agent's rules).

## Notes

- This is the **minimum** — one shared username/password, not multi-user
  accounts. For real multi-user accounts, see "Next step up" above.
- Always use a constant-time comparison and an HTTP-only cookie.
- Keep the user-facing wording plain.
