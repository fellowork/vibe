#!/usr/bin/env bash
#
# install.sh — installs Homebrew + Git and sets up your Git identity.
#
# Usage:
#   /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/fellowork/vibe/main/install.sh)"

set -eu

# 1. Ask for your Git identity first.
read -r -p "Full name: " GIT_NAME
read -r -p "Email address: " GIT_EMAIL

# 2. Install Homebrew.
if command -v brew >/dev/null 2>&1; then
  echo "Homebrew is already installed."
else
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

  # Homebrew only prints "Next steps" — add the PATH line to .zprofile ourselves,
  # then load it so `brew` works right away.
  BREW_BIN=/opt/homebrew/bin/brew
  [ -x "$BREW_BIN" ] || BREW_BIN=/usr/local/bin/brew

  if ! grep -qs 'brew shellenv' ~/.zprofile; then
    {
      echo
      echo "eval \"\$($BREW_BIN shellenv)\""
    } >> ~/.zprofile
  fi
  source ~/.zprofile
fi

# 3. Install Git and Node.js.
brew install git
source ~/.zprofile

brew install node@26
source ~/.zprofile

# 4. Store your identity in Git.
git config --global user.name "$GIT_NAME"
git config --global user.email "$GIT_EMAIL"

echo "Done. Git is set up as $GIT_NAME <$GIT_EMAIL>."
