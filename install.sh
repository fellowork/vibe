#!/usr/bin/env bash
#
# install.sh — installs Homebrew + Git + Node.js + pnpm + Vercel CLI + GitHub CLI + OpenCode,
# and sets up your Git identity and environment variables.
#
# Usage:
#   /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/fellowork/vibe/main/install.sh)"

set -eu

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
  npx get-pnpm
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
curl -fsSL "https://raw.githubusercontent.com/fellowork/vibe/main/parse-connection.js" -o /tmp/parse-connection.js
PARSE_OUTPUT="$(CONNECTION_STRING="$CONNECTION_STRING" node /tmp/parse-connection.js)" || { echo "Failed to parse the connection string." >&2; exit 1; }
eval "$PARSE_OUTPUT"

set_env DEEPSEEK_API_KEY "$DEEPSEEK_API_KEY"
set_env AI_GATEWAY_API_KEY "$AI_GATEWAY_API_KEY"
set_env VERCEL_TOKEN "$VERCEL_TOKEN"
set_env GH_TOKEN "$GH_TOKEN"

# 9. OpenCode desktop app.
if [ -d "/Applications/OpenCode.app" ]; then
  echo "OpenCode is already installed."
else
  echo "Downloading OpenCode…"
  DMG="/tmp/opencode-desktop.dmg"
  MOUNT="/tmp/opencode-mount"

  curl -L --progress-bar -o "$DMG" "https://opencode.ai/update/api/latest/desktop/opencode/opencode-desktop-mac-arm64.dmg"

  hdiutil attach "$DMG" -nobrowse -quiet -mountpoint "$MOUNT"
  APP="$(find "$MOUNT" -name "*.app" -print -quit)"
  ditto "$APP" "/Applications/$(basename "$APP")"
  hdiutil detach "$MOUNT" -quiet
  rm -f "$DMG"
  rmdir "$MOUNT" 2>/dev/null || true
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
    if ! curl -fsSL "${urls[$i]}" -o "${dests[$i]}"; then
      echo >&2
      echo "Download failed: ${urls[$i]}" >&2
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

# 12. Shared OpenCode config, global instructions, and skills.
download_files <<EOF
https://raw.githubusercontent.com/fellowork/vibe/main/opencode.jsonc $HOME/.config/opencode/opencode.json
https://raw.githubusercontent.com/fellowork/vibe/main/AGENTS.md $HOME/.config/opencode/AGENTS.md
https://raw.githubusercontent.com/fellowork/vibe/main/skills/new-app/SKILL.md $HOME/.config/opencode/skills/new-app/SKILL.md
https://raw.githubusercontent.com/fellowork/vibe/main/skills/ship/SKILL.md $HOME/.config/opencode/skills/ship/SKILL.md
https://raw.githubusercontent.com/fellowork/vibe/main/skills/persistence/SKILL.md $HOME/.config/opencode/skills/persistence/SKILL.md
https://raw.githubusercontent.com/fellowork/vibe/main/skills/fellowork-design/SKILL.md $HOME/.config/opencode/skills/fellowork-design/SKILL.md
https://raw.githubusercontent.com/fellowork/vibe/main/skills/fellowork-design/references/colors.md $HOME/.config/opencode/skills/fellowork-design/references/colors.md
https://raw.githubusercontent.com/fellowork/vibe/main/skills/fellowork-design/references/typography.md $HOME/.config/opencode/skills/fellowork-design/references/typography.md
https://raw.githubusercontent.com/fellowork/vibe/main/skills/fellowork-design/references/layout.md $HOME/.config/opencode/skills/fellowork-design/references/layout.md
https://raw.githubusercontent.com/fellowork/vibe/main/skills/fellowork-design/references/components.md $HOME/.config/opencode/skills/fellowork-design/references/components.md
EOF

# 13. Store your identity in Git.
git config --global user.name "$GIT_NAME"
git config --global user.email "$GIT_EMAIL"

# 14. Summary.
echo
if [ "${#INSTALLED[@]}" -gt 0 ]; then
  echo "Installed: ${INSTALLED[*]}"
else
  echo "Everything was already installed."
fi
echo "Git configured as: $GIT_NAME <$GIT_EMAIL>"
