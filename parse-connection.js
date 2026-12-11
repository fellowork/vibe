#!/usr/bin/env node
// parse-connection.js
//
// Parses the Vibe "connection string" JSON and emits shell `export` lines on
// stdout, while logging a summary of what it found to stderr (so the logs never
// pollute the machine-readable output).
//
// Tolerates three shapes of input:
//   1. A plain JSON object:   {"vercel_token":"..."}
//   2. A stringified object:  "{\"vercel_token\":\"...\"}"   (double-encoded)
//   3. An object wrapped in stray quotes:  "{"vercel_token":"..."}"
//
// Input (one of):
//   1. CONNECTION_STRING environment variable
//   2. first command-line argument
//   3. stdin (when piped)

const fs = require("node:fs");

const log = (msg) => console.error("[vibe-parse] " + msg);

const raw = (
  process.env.CONNECTION_STRING ||
  process.argv[2] ||
  (process.stdin.isTTY ? "" : fs.readFileSync(0, "utf8"))
).trim();

if (!raw) {
  log("ERROR: no connection string provided (use CONNECTION_STRING, an argument, or stdin).");
  process.exit(1);
}

// Parse the connection string into an object, tolerating the shapes above.
function parseConnection(input) {
  let value;

  // Direct parse first.
  try {
    value = JSON.parse(input);
  } catch (e) {
    // Not valid JSON directly — maybe it's wrapped in stray quotes.
    const stripped = input.replace(/^[\s"]+|[\s"]+$/g, "");
    if (stripped === input) {
      throw e; // no stray quotes to strip; rethrow the original error
    }
    log("  note: stripped surrounding quotes before parsing");
    value = JSON.parse(stripped); // may throw; propagate
  }

  // A stringified connection string parses to a string — parse it again.
  if (typeof value === "string") {
    log("  note: input was stringified (double-encoded), parsing the inner JSON");
    value = JSON.parse(value); // may throw; propagate
  }

  if (typeof value !== "object" || value === null || Array.isArray(value)) {
    throw new Error("expected a JSON object, got " + (value === null ? "null" : Array.isArray(value) ? "array" : typeof value));
  }
  return value;
}

let data;
try {
  data = parseConnection(raw);
} catch (err) {
  log("ERROR: connection string is not valid JSON: " + err.message);
  process.exit(1);
}

const vercelToken = typeof data.vercel_token === "string" ? data.vercel_token : "";
const githubToken = typeof data.github_token === "string" ? data.github_token : "";
const opencodeCreds = Array.isArray(data.opencode_creds) ? data.opencode_creds : [];

// Mask long secrets, show short values in full (for verifying test data).
const preview = (s) =>
  s.length === 0
    ? "''"
    : s.length <= 8
      ? JSON.stringify(s)
      : JSON.stringify(s.slice(0, 4) + "..." + s.slice(-3));

log("Parsed connection string OK");
log("  vercel_token   = " + (vercelToken ? preview(vercelToken) + " (" + vercelToken.length + " chars)" : "MISSING/empty"));
log("  github_token   = " + (githubToken ? preview(githubToken) + " (" + githubToken.length + " chars)" : "MISSING/empty"));
log("  opencode_creds = " + opencodeCreds.length + " credential(s)");
opencodeCreds.forEach((c, i) => {
  const key = c && c.value && c.value.key;
  log(
    "    [" + i + "] integration=" + (c.integrationID || "?") +
    " label=" + (c.label || "?") +
    " active=" + (c.active ? "true" : "false") +
    " key=" + (key ? "set" : "EMPTY")
  );
});

// Single-quote shell escaping so the output is safe to `eval` in bash.
const shq = (s) => "'" + String(s).replace(/'/g, "'\\''") + "'";

process.stdout.write(
  "VERCEL_TOKEN=" + shq(vercelToken) + "\n" +
  "GH_TOKEN=" + shq(githubToken) + "\n" +
  "OPENCODE_CREDS=" + shq(JSON.stringify(opencodeCreds)) + "\n"
);
