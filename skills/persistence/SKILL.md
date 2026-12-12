---
name: persistence
description: Set up and manage an app's data layer — MongoDB Atlas with Prisma (use Prisma v6, not v7), alternative databases, and Vercel Blob for files. Use when the app needs a database, stores records, or handles file uploads.
---

# Persistence

Set up and manage where an app stores its data.

## Database (default): MongoDB Atlas + Prisma

Provision MongoDB Atlas and accept its terms with this single API call. This is
the **only** Vercel REST call allowed — everything else goes through the
`vercel` CLI:

```bash
TEAM_ID=$(vercel teams ls --format json | grep -oE 'team_[A-Za-z0-9]+' | head -n 1)
NOW=$(date -u +%Y-%m-%dT%H:%M:%SZ)
curl -s -X POST "https://api.vercel.com/v1/integrations/integration/mongodbatlas/marketplace/auto-provision/atlas?teamId=$TEAM_ID" \
  -H "Authorization: Bearer $VERCEL_TOKEN" \
  -H "Content-Type: application/json" \
  -d "{\"name\":\"<name>\",\"metadata\":{\"clusterTier\":\"FREE\",\"vercelRegion\":\"fra1\"},\"acceptedPolicies\":{\"toc\":\"$NOW\",\"privacy\":\"$NOW\",\"eula\":\"$NOW\"},\"source\":\"cli\"}"
```

Replace `<name>` with the app name. The team ID is fetched from the Vercel CLI
(`vercel teams ls`), not hardcoded. The `acceptedPolicies` (with the current
timestamp) accepts the terms — Vercel Integration Marketplace End User
Addendum, MongoDB Atlas Terms, MongoDB Atlas Privacy Policy, and data sharing
(Vercel ID, email, usage data). The response contains the connection string;
use it for the app.

Then use Prisma ORM with the MongoDB connector.

> **Version constraint (important):** Prisma v7 does **not** support MongoDB
> yet. Use the latest **Prisma v6** release (6.x) for MongoDB projects. Do not
> upgrade to Prisma v7.

## Prisma in the build and dev scripts

`prisma generate` must run before every build and dev, or the Prisma client is
missing/stale and the app breaks (Vercel runs the build during deploy, so this
is critical). Add it first in `package.json`, keeping `next build` / `next dev`
last:

```json
"scripts": {
  "build": "prisma generate && tsc --noEmit && next build",
  "dev": "prisma generate && next dev"
}
```

Any other steps (lint, etc.) go in the middle. Never let a build or dev start
without `prisma generate` first.

## Other databases — only when MongoDB does not fit

- Relational/SQL → Neon Postgres (`vercel install neon`) or Prisma Postgres
  (`vercel install prisma`).
- Auth + realtime + storage in one → Supabase (`vercel install supabase`).
- Cache / key-value → Upstash Redis (`vercel install upstash`).

## Files and uploads

- Vercel Blob: `vercel storage create --type blob`, or the `@vercel/blob` SDK.

## Inspect

- `vercel storage status`, `vercel storage list`.

## Notes

- Provisioning a database or deleting a resource asks the user for confirmation
  (it can create or destroy data and may affect billing).
- Keep secrets out of the repository; use Vercel environment variables.
