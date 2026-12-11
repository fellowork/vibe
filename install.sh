#!/usr/bin/env bash
#
# install.sh — installs Homebrew + Git + Node.js and sets up your Git identity.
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
  INSTALLED+=(Node.js)
fi

# 5. Store your identity in Git.
git config --global user.name "$GIT_NAME"
git config --global user.email "$GIT_EMAIL"

# 6. Summary.
echo
if [ "${#INSTALLED[@]}" -gt 0 ]; then
  echo "Installed: ${INSTALLED[*]}"
else
  echo "Everything was already installed."
fi
echo "Git configured as: $GIT_NAME <$GIT_EMAIL>"
