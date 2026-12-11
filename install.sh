#!/usr/bin/env bash
#
# install.sh — installs Homebrew + Git + Node.js + pnpm + OpenCode, and sets up your Git identity.
#
# Usage:
#   /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/fellowork/vibe/main/install.sh)"

set -eu

INSTALLED=()

# 1. Ask for your Git identity first.
read -r -p "Full name: " GIT_NAME
read -r -p "Email address: " GIT_EMAIL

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

# 6. OpenCode desktop app.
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

# 7. OpenCode CLI (so `opencode` works in the terminal).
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

# 8. Store your identity in Git.
git config --global user.name "$GIT_NAME"
git config --global user.email "$GIT_EMAIL"

# 9. Summary.
echo
if [ "${#INSTALLED[@]}" -gt 0 ]; then
  echo "Installed: ${INSTALLED[*]}"
else
  echo "Everything was already installed."
fi
echo "Git configured as: $GIT_NAME <$GIT_EMAIL>"
