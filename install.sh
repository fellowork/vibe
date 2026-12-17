#!/usr/bin/env bash
#
# install.sh — installs Homebrew + Git + Node.js + pnpm + Vercel CLI + GitHub CLI + OpenCode,
# and sets up your Git identity and environment variables.
#
# Usage (production):
#   /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/fellowork/vibe/main/install.sh)"
#
# Developers testing unreleased changes can run from the dev branch instead:
#   BRANCH=dev /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/fellowork/vibe/dev/install.sh)"

set -eu

# Which branch to fetch shared files from. Defaults to main (production).
BRANCH="${BRANCH:-main}"

INSTALLED=()

SHELL_ENV="$HOME/.zshrc"

# Write an environment variable to ~/.zshrc. Idempotent: re-running with a
# new value overwrites the previous one.
set_env() {
  local name="$1" value="$2"
  [ -n "$value" ] || return 0
  [ -f "$SHELL_ENV" ] || : > "$SHELL_ENV"
  grep -v "^export ${name}=" "$SHELL_ENV" > "$SHELL_ENV.tmp" 2>/dev/null || true
  mv "$SHELL_ENV.tmp" "$SHELL_ENV"
  printf 'export %s="%s"\n' "$name" "$value" >> "$SHELL_ENV"
}

# 1. Ask for your Git identity and connection string first.
read -r -p "Full name: " GIT_NAME
read -r -p "Email address: " GIT_EMAIL
read -r -p "Vibe coding connection string: " CONNECTION_STRING

# 2. Homebrew.
if command -v brew >/dev/null 2>&1; then
  echo "Homebrew is already installed."
else
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

  BREW_BIN=/opt/homebrew/bin/brew
  [ -x "$BREW_BIN" ] || BREW_BIN=/usr/local/bin/brew

  if ! grep -qs 'brew shellenv' ~/.zprofile; then
    {
      echo
      echo "eval \"\$($BREW_BIN shellenv)\""
    } >> ~/.zprofile
  fi
  source ~/.zprofile
  INSTALLED+=(Homebrew)
fi

# 3. Git.
if command -v git >/dev/null 2>&1; then
  echo "Git is already installed."
else
  brew install git
  INSTALLED+=(Git)
fi

# 4. Node.js.
if command -v node >/dev/null 2>&1; then
  echo "Node.js is already installed."
else
  brew install node@26
  npm install -g npm@latest
  INSTALLED+=(Node.js)
fi

# 5. pnpm.
if command -v pnpm >/dev/null 2>&1; then
  echo "pnpm is already installed."
else
  npx -y get-pnpm
  INSTALLED+=(pnpm)
fi

# Make pnpm available in this session (the installer configures future shells).
export PNPM_HOME="$HOME/Library/pnpm"
export PATH="$PNPM_HOME/bin:$PATH"

# 6. Vercel CLI.
if command -v vercel >/dev/null 2>&1; then
  echo "Vercel CLI is already installed."
else
  brew install --cask vercel
  INSTALLED+=(Vercel-CLI)
fi

# 7. GitHub CLI.
if command -v gh >/dev/null 2>&1; then
  echo "GitHub CLI is already installed."
else
  brew install gh
  INSTALLED+=(GitHub-CLI)
fi

# 8. Environment variables from the connection string.
PARSE_JS="$(mktemp /tmp/parse-connection.XXXXXX)"
curl -fsSL --retry 3 --retry-all-errors "https://raw.githubusercontent.com/fellowork/vibe/$BRANCH/parse-connection.js" -o "$PARSE_JS"
PARSE_OUTPUT="$(CONNECTION_STRING="$CONNECTION_STRING" node "$PARSE_JS")" || { echo "Failed to parse the connection string." >&2; exit 1; }
eval "$PARSE_OUTPUT"
rm -f "$PARSE_JS"

set_env DEEPSEEK_API_KEY "$DEEPSEEK_API_KEY"
set_env AI_GATEWAY_API_KEY "$AI_GATEWAY_API_KEY"
set_env EXA_API_KEY "$EXA_API_KEY"
set_env BREVO_API_KEY "$BREVO_API_KEY"
set_env BREVO_MCP_KEY "$BREVO_MCP_KEY"
set_env VERCEL_TOKEN "$VERCEL_TOKEN"
set_env GH_TOKEN "$GH_TOKEN"

# 9. OpenCode desktop app.
if [ -d "/Applications/OpenCode.app" ]; then
  echo "OpenCode is already installed."
else
  echo "Downloading OpenCode…"
  TMP_DIR="$(mktemp -d /tmp/opencode.XXXXXX)"
  DMG="$TMP_DIR/opencode-desktop.dmg"
  MOUNT="$TMP_DIR/opencode-mount"

  curl -L --progress-bar --retry 3 --retry-all-errors -o "$DMG" "https://opencode.ai/update/api/latest/desktop/opencode/opencode-desktop-mac-arm64.dmg"

  hdiutil attach "$DMG" -nobrowse -quiet -mountpoint "$MOUNT"
  APP="$(find "$MOUNT" -name "*.app" -print -quit)"
  ditto "$APP" "/Applications/$(basename "$APP")"
  hdiutil detach "$MOUNT" -quiet
  rm -f "$DMG"
  rmdir "$MOUNT" 2>/dev/null || true
  rmdir "$TMP_DIR" 2>/dev/null || true
  INSTALLED+=(OpenCode)
fi

# 10. OpenCode CLI (so `opencode` works in the terminal).
mkdir -p ~/.local/bin
ln -sf "/Applications/OpenCode.app/Contents/Resources/opencode-cli" ~/.local/bin/opencode

# Make sure ~/.local/bin is on PATH, otherwise the command won't be found.
if ! grep -qsF '.local/bin' ~/.zprofile; then
  {
    echo
    echo 'export PATH="$HOME/.local/bin:$PATH"'
  } >> ~/.zprofile
fi
source ~/.zprofile
hash -r

# 11. Register the API keys with the OpenCode background server.
# The server is launched by the OpenCode desktop app (not your shell), so it
# never reads ~/.zshrc. `service set env` writes the keys into the server's
# own managed environment, which it reads regardless of how it was started.
[ -n "$DEEPSEEK_API_KEY" ] && "$HOME/.local/bin/opencode" service set env DEEPSEEK_API_KEY "$DEEPSEEK_API_KEY"
[ -n "$AI_GATEWAY_API_KEY" ] && "$HOME/.local/bin/opencode" service set env AI_GATEWAY_API_KEY "$AI_GATEWAY_API_KEY"
[ -n "$EXA_API_KEY" ] && "$HOME/.local/bin/opencode" service set env EXA_API_KEY "$EXA_API_KEY"
[ -n "$BREVO_API_KEY" ] && "$HOME/.local/bin/opencode" service set env BREVO_API_KEY "$BREVO_API_KEY"
[ -n "$BREVO_MCP_KEY" ] && "$HOME/.local/bin/opencode" service set env BREVO_MCP_KEY "$BREVO_MCP_KEY"

# Download "URL DEST" pairs from stdin (one per line) with a progress bar.
download_files() {
  local total=0 i pct filled bar j url dest
  local -a urls dests
  while read -r url dest; do
    [ -n "$url" ] || continue
    urls+=("$url")
    dests+=("$dest")
    total=$((total + 1))
  done

  for ((i = 0; i < total; i++)); do
    mkdir -p "$(dirname "${dests[$i]}")"
    if ! curl -fsSL --retry 3 --retry-all-errors "${urls[$i]}" -o "${dests[$i]}"; then
      echo >&2
      echo "Download failed: ${urls[$i]}" >&2
      echo "Check your internet connection and free disk space, then try again." >&2
      exit 1
    fi
    pct=$(((i + 1) * 100 / total))
    filled=$((pct / 5))
    bar=""
    for ((j = 0; j < 20; j++)); do
      if [ "$j" -lt "$filled" ]; then bar="${bar}#"; else bar="${bar}."; fi
    done
    printf "\r[%s] %3d%% (%d/%d) %-20s" "$bar" "$pct" "$((i + 1))" "$total" "$(basename "${dests[$i]}")"
  done
  printf "\n"
}

# 12. Shared OpenCode config, agents, and commands. The instructions (AGENTS.md)
# and skills are fetched by OpenCode directly from this repo via the `instructions`
# and `skills` entries in the config, so they stay up to date without reinstalling.
download_files <<EOF
https://raw.githubusercontent.com/fellowork/vibe/$BRANCH/opencode.jsonc $HOME/.config/opencode/opencode.json
https://raw.githubusercontent.com/fellowork/vibe/$BRANCH/agents/infrastructure-setup-agent.md $HOME/.config/opencode/agents/infrastructure-setup-agent.md
https://raw.githubusercontent.com/fellowork/vibe/$BRANCH/agents/security-checker.md $HOME/.config/opencode/agents/security-checker.md
https://raw.githubusercontent.com/fellowork/vibe/$BRANCH/commands/sync.md $HOME/.config/opencode/commands/sync.md
EOF

# Remove the old agent name if a previous install left it behind.
rm -f "$HOME/.config/opencode/agents/infra.md"

# 12b. Fall back to a random web search provider when no Exa key was provided.
if [ -z "${EXA_API_KEY:-}" ]; then
  sed -i '' 's/"provider": "exa"/"provider": "random"/' "$HOME/.config/opencode/opencode.json"
fi

# 12c. For a developer install from a branch other than main, point the shared
# instructions and skills in the downloaded config at the same branch.
if [ "$BRANCH" != "main" ]; then
  sed -i '' "s|fellowork/vibe/main|fellowork/vibe/$BRANCH|g" "$HOME/.config/opencode/opencode.json"
fi

# 13. Store your identity in Git.
git config --global user.name "$GIT_NAME"
git config --global user.email "$GIT_EMAIL"

# 14. Restart the OpenCode background service so it starts cleanly with the
# fresh config and keys — after a reset+reinstall this makes the app connect
# automatically instead of asking for a manual reconnect.
if [ -x "$HOME/.local/bin/opencode" ] || [ -L "$HOME/.local/bin/opencode" ]; then
  "$HOME/.local/bin/opencode" service restart >/dev/null 2>&1 || true
fi

# 15. Summary.
echo
if [ "${#INSTALLED[@]}" -gt 0 ]; then
  echo "Installed: ${INSTALLED[*]}"
else
  echo "Everything was already installed."
fi
echo "Git configured as: $GIT_NAME <$GIT_EMAIL>"
