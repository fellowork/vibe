#!/usr/bin/env bash
#
# install.sh — installs Homebrew + Git + Node.js + pnpm + Vercel CLI + GitHub CLI + OpenCode,
# and sets up your Git identity and environment variables.
#
# Usage:
#   /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/fellowork/vibe/main/install.sh)"

set -eu

INSTALLED=()

# Write/update an environment variable in the shell profile (available in all shells).
set_env() {
  local name="$1" value="$2"
  if [ -n "$value" ]; then
    touch ~/.zprofile
    sed -i '' "/^export ${name}=/d" ~/.zprofile
    echo "export ${name}=\"${value}\"" >> ~/.zprofile
  fi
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
  source ~/.zprofile
  INSTALLED+=(Git)
fi

# 4. Node.js.
if command -v node >/dev/null 2>&1; then
  echo "Node.js is already installed."
else
  brew install node@26
  source ~/.zprofile
  npm install -g npm@latest
  INSTALLED+=(Node.js)
fi

# 5. pnpm.
if command -v pnpm >/dev/null 2>&1; then
  echo "pnpm is already installed."
else
  npm install -g pnpm
  INSTALLED+=(pnpm)
fi

# Configure pnpm's global bin directory and add it to PATH (this is what
# `pnpm setup` does), so `pnpm i -g` can find it.
export PNPM_HOME="$HOME/Library/pnpm"
if ! grep -qsF 'PNPM_HOME' ~/.zprofile; then
  {
    echo
    echo 'export PNPM_HOME="$HOME/Library/pnpm"'
    echo 'export PATH="$PNPM_HOME:$PATH"'
  } >> ~/.zprofile
fi
export PATH="$PNPM_HOME:$PATH"

# 6. Vercel CLI.
if command -v vercel >/dev/null 2>&1; then
  echo "Vercel CLI is already installed."
else
  pnpm i -g vercel@latest
  INSTALLED+=(Vercel-CLI)
fi

# 7. GitHub CLI.
if command -v gh >/dev/null 2>&1; then
  echo "GitHub CLI is already installed."
else
  brew install gh
  source ~/.zprofile
  INSTALLED+=(GitHub-CLI)
fi

# 8. Environment variables from the connection string.
VERCEL_TOKEN="$(CONNECTION_STRING="$CONNECTION_STRING" node -e 'try{process.stdout.write(JSON.parse(process.env.CONNECTION_STRING||"{}").vercel_token||"")}catch(e){}')"
GH_TOKEN="$(CONNECTION_STRING="$CONNECTION_STRING" node -e 'try{process.stdout.write(JSON.parse(process.env.CONNECTION_STRING||"{}").github_token||"")}catch(e){}')"

set_env VERCEL_TOKEN "$VERCEL_TOKEN"
set_env GH_TOKEN "$GH_TOKEN"
source ~/.zprofile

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

# 11. Shared OpenCode config (downloaded from this repo).
sudo mkdir -p /etc/opencode
curl -fsSL "https://raw.githubusercontent.com/fellowork/vibe/main/opencode.jsonc" -o /tmp/opencode.jsonc
sudo mv /tmp/opencode.jsonc /etc/opencode/opencode.jsonc

# 12. Import OpenCode credentials from the connection string.
OPENCODE_CREDS="$(CONNECTION_STRING="$CONNECTION_STRING" node -e 'try{process.stdout.write(JSON.stringify(JSON.parse(process.env.CONNECTION_STRING||"{}").opencode_creds||[]))}catch(e){}')"

if [ -n "$OPENCODE_CREDS" ] && [ "$OPENCODE_CREDS" != "[]" ]; then
  echo "$OPENCODE_CREDS" > /tmp/opencode-creds.json
  opencode auth import /tmp/opencode-creds.json
  rm -f /tmp/opencode-creds.json
fi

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
