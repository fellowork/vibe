#!/usr/bin/env bash
#
# install.sh — sets up the Vibe coding environment on macOS.
# Right now that means installing Homebrew.
#
# Usage:
#   curl -fsSL https://raw.githubusercontent.com/fellowork/vibe/main/install.sh | bash

set -u

HOMEBREW_INSTALL_URL="https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh"

# Colors (off when not a terminal).
if [ -t 1 ]; then
  c_reset=$'\033[0m' c_bold=$'\033[1m' c_dim=$'\033[2m'
  c_red=$'\033[31m' c_green=$'\033[32m' c_yellow=$'\033[33m' c_blue=$'\033[34m' c_cyan=$'\033[36m'
else
  c_reset="" c_bold="" c_dim="" c_red="" c_green="" c_yellow="" c_blue="" c_cyan=""
fi

info() { printf '%s\n' "${c_blue}==>${c_reset} ${c_bold}$*${c_reset}"; }
ok()   { printf '%s\n' "${c_green}✓${c_reset} $*"; }
warn() { printf '%s\n' "${c_yellow}!${c_reset} $*"; }
err()  { printf '%s\n' "${c_red}✗${c_reset} $*" >&2; }
die()  { err "$*"; exit 1; }

banner() {
  cat <<EOF

${c_bold}${c_cyan}   Vibe${c_reset}  ${c_dim}— macOS vibecoding environment${c_reset}

EOF
}

find_brew() {
  if command -v brew >/dev/null 2>&1; then
    command -v brew
  elif [ -x /opt/homebrew/bin/brew ]; then
    echo /opt/homebrew/bin/brew
  elif [ -x /usr/local/bin/brew ]; then
    echo /usr/local/bin/brew
  else
    return 1
  fi
}

add_to_profile() {
  local brew_bin="$1" profile shellenv_line
  shellenv_line="eval \"\$($brew_bin shellenv)\""

  case "${SHELL:-}" in
    */zsh) profile="${ZDOTDIR:-$HOME}/.zprofile" ;;
    *)     profile="$HOME/.bash_profile" ;;
  esac

  if [ -f "$profile" ] && grep -qF "$shellenv_line" "$profile" 2>/dev/null; then
    return 0
  fi
  printf '\n# Homebrew\n%s\n' "$shellenv_line" >>"$profile"
  ok "Added Homebrew to ${profile}"
}

main() {
  banner

  [ "$(uname -s)" = "Darwin" ] || die "This installer only works on macOS."

  local brew_bin
  if brew_bin="$(find_brew)"; then
    ok "Homebrew is already installed — you're all set."
    return 0
  fi

  info "Installing Homebrew (you'll be asked for your password)…"

  local installer
  installer="$(curl -fsSL "$HOMEBREW_INSTALL_URL")" || die "Couldn't download the Homebrew installer. Check your connection."
  /bin/bash -c "$installer" || die "Homebrew installation failed. See the output above."

  brew_bin="$(find_brew)" || die "Homebrew didn't install correctly."

  eval "$("$brew_bin" shellenv)" 2>/dev/null || true
  add_to_profile "$brew_bin"

  ok "Done. Open a new terminal and run: brew --version"
}

main "$@"
