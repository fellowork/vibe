#!/usr/bin/env bash
#
# install.sh — one-shot installer for the Vibe coding environment on macOS.
#
# Currently bootstraps the foundation: Homebrew.
# (More tooling — Node.js, OpenCode, etc. — is coming soon.)
#
# Usage:
#   curl -fsSL https://raw.githubusercontent.com/fellowork/vibe/main/install.sh | bash
#   # or, after cloning/downloading:
#   bash install.sh
#
# Safe & idempotent: it detects an existing Homebrew and skips the install,
# and never clobbers your shell profile.

set -u

# --- Configuration -----------------------------------------------------------

# Official Homebrew installer.
HOMEBREW_INSTALL_URL="https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh"

# --- Output helpers ----------------------------------------------------------

# No colors when stdout is not a TTY (e.g. piped logs).
if [ -t 1 ]; then
  c_reset=$'\033[0m'
  c_bold=$'\033[1m'
  c_dim=$'\033[2m'
  c_red=$'\033[31m'
  c_green=$'\033[32m'
  c_yellow=$'\033[33m'
  c_blue=$'\033[34m'
  c_cyan=$'\033[36m'
else
  c_reset="" c_bold="" c_dim="" c_red="" c_green="" c_yellow="" c_blue="" c_cyan=""
fi

info() { printf '%s\n' "${c_blue}==>${c_reset} ${c_bold}$*${c_reset}"; }
ok()   { printf '%s\n' "${c_green}✓${c_reset} $*"; }
warn() { printf '%s\n' "${c_yellow}!→${c_reset} $*"; }
err()  { printf '%s\n' "${c_red}✗${c_reset} $*" >&2; }
step() { printf '\n%s\n' "${c_cyan}${c_bold}${*}${c_reset}"; }

die() {
  err "$*"
  exit 1
}

banner() {
  cat <<EOF

${c_bold}${c_cyan}   Vibe${c_reset}  ${c_dim}— macOS vibecoding environment${c_reset}
  ${c_dim}Bootstrapping Homebrew…${c_reset}

EOF
}

# --- Helpers -----------------------------------------------------------------

command_exists() {
  command -v "$1" >/dev/null 2>&1
}

# Detected on first successful use of a Homebrew binary path.
detect_arch() {
  local arch
  arch="$(uname -m)"
  case "$arch" in
    arm64|aarch64) echo "arm64" ;;
    x86_64)        echo "x86_64" ;;
    *)             echo "unknown" ;;
  esac
}

# Homebrew's default prefix for the current architecture.
default_prefix() {
  case "$(detect_arch)" in
    arm64) echo "/opt/homebrew" ;;
    x86_64) echo "/usr/local" ;;
    *) die "Unsupported architecture: $(uname -m)" ;;
  esac
}

# Find an existing Homebrew installation, if any.
find_brew() {
  if command_exists brew; then
    command -v brew
  elif [ -x "$(default_prefix)/bin/brew" ]; then
    echo "$(default_prefix)/bin/brew"
  else
    return 1
  fi
}

# Load Homebrew into the current shell's environment (PATH, man, etc.).
activate_brew() {
  local brew_bin="$1"
  eval "$("$brew_bin" shellenv)" 2>/dev/null || true
}

# Add the `brew shellenv` line to the user's shell profile, idempotently.
ensure_shell_profile() {
  local brew_bin="$1"
  local shellenv_line profile

  shellenv_line="eval \"\$($brew_bin shellenv)\""

  case "${SHELL:-}" in
    */zsh)  profile="${ZDOTDIR:-$HOME}/.zprofile" ;;
    */bash) profile="$HOME/.bash_profile" ;;
    *)      profile="${ZDOTDIR:-$HOME}/.zprofile" ;;
  esac

  # Never touch the profile if the line is already present.
  if [ -f "$profile" ] && grep -qF "$shellenv_line" "$profile" 2>/dev/null; then
    return 0
  fi

  info "Adding Homebrew to ${profile}"
  printf '\n# Added by Vibe installer (Homebrew)\n%s\n' "$shellenv_line" >>"$profile"
  ok "Updated ${profile}"
}

# --- Pre-flight checks --------------------------------------------------------

check_os() {
  [ "$(uname -s)" = "Darwin" ] || die "This installer targets macOS only (detected: $(uname -s))."
}

# Confirm admin access up front so a permission problem fails loudly here,
# instead of halfway through the Homebrew install.
check_sudo() {
  # If credentials are already cached, don't bother prompting.
  if sudo -n true 2>/dev/null; then
    ok "Admin access already available."
    return 0
  fi

  info "Installing to $(default_prefix) needs your admin password."
  info "You'll be prompted once now; your password is not stored by this script."
  if ! sudo -v; then
    die "Couldn't get admin access. Make sure your account has administrator rights and enter the correct password."
  fi
  ok "Admin access confirmed."

  # Keep the credential fresh in the background in case the install is slow
  # (sudo's timestamp expires after a few minutes by default).
  (
    while true; do
      sudo -n true
      sleep 60
      kill -0 "$$" 2>/dev/null || exit 0
    done
  ) 2>/dev/null &
}

# --- Main ---------------------------------------------------------------------

main() {
  banner

  step "1/3 · Pre-flight"
  check_os
  ok "macOS detected ($(sw_vers -productVersion 2>/dev/null || echo unknown)), $(detect_arch)"

  local brew_bin
  if brew_bin="$(find_brew)"; then
    step "2/3 · Homebrew"
    ok "Homebrew is already installed: ${brew_bin}"
    activate_brew "$brew_bin"
    info "Homebrew $(brew --version 2>/dev/null | head -n1)"
    step "3/3 · Done"
    ok "Nothing to install — you're all set."
    return 0
  fi

  # Homebrew is not present — install it.
  step "2/3 · Installing Homebrew"
  info "No existing Homebrew found; downloading the official installer."
  info "Homebrew installs to $(default_prefix), which requires admin access."

  check_sudo

  local rc=0
  if [ -t 0 ]; then
    /bin/bash -c "$(curl -fsSL "$HOMEBREW_INSTALL_URL")"
    rc=$?
  else
    # stdin is not a TTY (we were piped in), so run the Homebrew installer
    # non-interactively; sudo will still ask for a password on the terminal.
    info "Running non-interactively (stdin is piped)."
    NONINTERACTIVE=1 /bin/bash -c "$(curl -fsSL "$HOMEBREW_INSTALL_URL")"
    rc=$?
  fi

  if [ "$rc" -ne 0 ]; then
    die "Homebrew installation failed (exit code $rc). See the output above for details."
  fi

  brew_bin="$(find_brew)" || die "Homebrew install reported success, but 'brew' was not found at $(default_prefix)/bin/brew."

  step "3/3 · Configure"
  activate_brew "$brew_bin"
  ensure_shell_profile "$brew_bin"

  step "Done"
  ok "Homebrew $(brew --version 2>/dev/null | head -n1) installed at ${brew_bin}"
  warn "Open a new terminal (or run 'source ${ZDOTDIR:-$HOME}/.zprofile') to use 'brew'."
  info "Next up (coming soon): Node.js, OpenCode, and the rest of the Vibe toolchain."
}

main "$@"
