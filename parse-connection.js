#!/usr/bin/env node
// parse-connection.js — parse the Vibe connection string into shell exports.
// Accepts a plain JSON object, a stringified object, or one wrapped in quotes.

const fs = require("node:fs");

const raw = (
  process.env.CONNECTION_STRING ||
  process.argv[2] ||
  (process.stdin.isTTY ? "" : fs.readFileSync(0, "utf8"))
).trim();

if (!raw) {
  console.error("[vibe-parse] error: no connection string provided");
  process.exit(1);
}

function parse(input) {
  let value;
  try {
    value = JSON.parse(input);
  } catch (e) {
    const stripped = input.replace(/^[\s"]+|[\s"]+$/g, "");
    if (stripped === input) throw e;
    value = JSON.parse(stripped);
  }
  if (typeof value === "string") value = JSON.parse(value);
  if (typeof value !== "object" || value === null || Array.isArray(value)) {
    throw new Error("expected a JSON object");
  }
  return value;
}

let data;
try {
  data = parse(raw);
} catch (err) {
  console.error("[vibe-parse] error: invalid connection string: " + err.message);
  process.exit(1);
}

const q = (s) => "'" + String(s).replace(/'/g, "'\\''") + "'";

process.stdout.write(
  "VERCEL_TOKEN=" + q(typeof data.vercel_token === "string" ? data.vercel_token : "") + "\n" +
  "GH_TOKEN=" + q(typeof data.github_token === "string" ? data.github_token : "") + "\n" +
  "OPENCODE_CREDS=" + q(JSON.stringify(Array.isArray(data.opencode_creds) ? data.opencode_creds : [])) + "\n"
);
