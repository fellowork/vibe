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
const val = (k) => (typeof data[k] === "string" ? data[k] : "");

process.stdout.write(
  "DEEPSEEK_API_KEY=" + q(val("deepseek_api_key")) + "\n" +
  "AI_GATEWAY_API_KEY=" + q(val("ai_gateway_api_key")) + "\n" +
  "EXA_API_KEY=" + q(val("exa_api_key")) + "\n" +
  "BREVO_API_KEY=" + q(val("brevo_api_key")) + "\n" +
  "BREVO_MCP_KEY=" + q(val("brevo_mcp_key")) + "\n" +
  "VERCEL_TOKEN=" + q(val("vercel_token")) + "\n" +
  "GH_TOKEN=" + q(val("github_token")) + "\n"
);
