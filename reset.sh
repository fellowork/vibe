#!/usr/bin/env bash
#
# reset.sh — removes everything the Vibe installer set up, plus any other
# Node.js or pnpm version already on the machine, so a fresh install starts
# clean and without conflicts.
#
# Usage:
#   /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/fellowork/vibe/main/reset.sh)"

set -eu

# Remove every line matching a pattern from a file. Idempotent and safe when
# the file does not exist or the pattern is not present.
remove_lines() {
  local file="$1" pattern="$2"
  [ -f "$file" ] || return 0
  grep -v "$pattern" "$file" > "$file.tmp" 2>/dev/null || true
  mv "$file.tmp" "$file"
}

# --- Confirm first: this deletes a lot. ---
echo "Das entfernt Vibe und alles, was installiert wurde:"
echo "  - OpenCode, inklusive aller gespeicherten Gespräche und Einstellungen"
echo "  - alle auf diesem Mac gefundenen Node.js- und pnpm-Versionen"
echo "  - die Entwickler-Werkzeuge (Homebrew, Git, Vercel CLI, GitHub CLI)"
echo "  - eure Zugangsschlüssel sowie euren hinterlegten Namen und E-Mail"
read -r -p "Wirklich alles entfernen? (yes/ja): " CONFIRM
case "$(printf '%s' "$CONFIRM" | tr '[:upper:]' '[:lower:]')" in
  yes | ja) ;;
  *)
    echo "Abgebrochen."
    exit 0
    ;;
esac

# --- 1. Stop OpenCode so no files are locked while we remove them. ---
if [ -x "$HOME/.local/bin/opencode" ] || [ -L "$HOME/.local/bin/opencode" ]; then
  "$HOME/.local/bin/opencode" service stop >/dev/null 2>&1 || true
elif command -v opencode >/dev/null 2>&1; then
  opencode service stop >/dev/null 2>&1 || true
fi
osascript -e 'quit app "OpenCode"' >/dev/null 2>&1 || true
pkill -x OpenCode >/dev/null 2>&1 || true

# --- 2. Remove the OpenCode desktop app. ---
rm -rf "/Applications/OpenCode.app"

# --- 3. Remove the OpenCode CLI link and all its data folders. ---
rm -f "$HOME/.local/bin/opencode"
rmdir "$HOME/.local/bin" 2>/dev/null || true

for dir in \
  "$HOME/.config/opencode" \
  "$HOME/.local/share/opencode" \
  "$HOME/.local/state/opencode" \
  "$HOME/.cache/opencode" \
  "$HOME/.opencode" \
  "$HOME/Library/Application Support/ai.opencode.desktop" \
  "$HOME/Library/Caches/ai.opencode.desktop" \
  "$HOME/Library/Caches/@opencode-aidesktop-updater" \
  "$HOME/Library/Logs/ai.opencode.desktop" \
  "$HOME/Library/WebKit/ai.opencode.desktop" \
  "$HOME/Library/HTTPStorages/ai.opencode.desktop" \
  "$HOME/Library/Saved Application State/ai.opencode.desktop.savedState"; do
  # Best-effort: macOS protects a few system-managed files (see below), so we
  # keep going even if one file refuses to be deleted.
  rm -rf "$dir" 2>/dev/null || true
done
rm -f "$HOME/Library/Preferences/ai.opencode.desktop.plist" 2>/dev/null || true

# macOS protects the "recent items" list (com.apple.sharedfilelist) and clears
# it on its own once the app is gone, so we leave it alone.

# The installer also drops temp files in /tmp. Remove them too so a reinstall
# starts fully clean, and so a second user on this Mac is not blocked by a
# file left behind by the first.
rm -f /tmp/parse-connection.* /tmp/opencode-desktop.dmg 2>/dev/null || true
rm -rf /tmp/opencode-mount /tmp/opencode.* 2>/dev/null || true

# --- 4. Remove the access keys from the shell profile. ---
remove_lines "$HOME/.zshrc" "^export DEEPSEEK_API_KEY="
remove_lines "$HOME/.zshrc" "^export AI_GATEWAY_API_KEY="
remove_lines "$HOME/.zshrc" "^export EXA_API_KEY="
remove_lines "$HOME/.zshrc" "^export BREVO_API_KEY="
remove_lines "$HOME/.zshrc" "^export BREVO_MCP_KEY="
remove_lines "$HOME/.zshrc" "^export VERCEL_TOKEN="
remove_lines "$HOME/.zshrc" "^export GH_TOKEN="

# --- 5. Remove Node.js — every version, from every installer, so a reinstall
#        starts without a wrong or older version getting in the way. ---
echo "Entferne Node.js …"

# Homebrew formulas: `node` and every versioned `node@XX`.
if command -v brew >/dev/null 2>&1; then
  for pkg in $(brew list --formula 2>/dev/null | grep -E '^node(@.*)?$' || true); do
    brew uninstall --ignore-dependencies "$pkg" >/dev/null 2>&1 || true
  done
fi

# Node version managers and their data.
rm -rf \
  "$HOME/.nvm" \
  "$HOME/.volta" \
  "$HOME/.fnm" \
  "$HOME/.config/fnm" \
  "$HOME/.local/share/fnm" \
  "$HOME/Library/Application Support/fnm" \
  "$HOME/Library/Caches/fnm" \
  "$HOME/.n" \
  "$HOME/.cache/node"

# The official installer puts Node straight into /usr/local, as does the old
# `n` manager. Remove those files with sudo. Symlinks are skipped so we never
# touch Homebrew's own files (which are symlinks into the Cellar).
node_pkg_paths=(
  /usr/local/bin/node /usr/local/bin/npm /usr/local/bin/npx
  /usr/local/bin/corepack /usr/local/bin/yarn /usr/local/bin/pnpm
  /usr/local/bin/n
  /usr/local/lib/node_modules
  /usr/local/include/node
  /usr/local/share/doc/node
  /usr/local/share/man/man1/node.1
  /usr/local/n
)
needs_sudo=0
for p in "${node_pkg_paths[@]}"; do
  if [ ! -L "$p" ] && [ -e "$p" ]; then
    needs_sudo=1
    break
  fi
done
if [ "$needs_sudo" -eq 1 ]; then
  sudo -v 2>/dev/null || true
fi
for p in "${node_pkg_paths[@]}"; do
  if [ -L "$p" ]; then
    continue
  fi
  if [ -e "$p" ]; then
    sudo rm -rf "$p" 2>/dev/null || rm -rf "$p" 2>/dev/null || true
  fi
done

# --- 6. Remove pnpm — every install location, so no old store or global remains. ---
echo "Entferne pnpm …"
rm -rf \
  "$HOME/Library/pnpm" \
  "$HOME/.config/pnpm" \
  "$HOME/.local/share/pnpm" \
  "$HOME/.cache/pnpm" \
  "$HOME/.pnpm-store" \
  "$HOME/Library/Caches/pnpm"
rm -f "$HOME/.local/bin/pnpm" "$HOME/.local/bin/pnpx" 2>/dev/null || true

# --- 7. Remove npm's cache and config so a reinstall starts clean. ---
rm -rf "$HOME/.npm" "$HOME/.npmrc"

# --- 8. Remove PATH entries and version-manager lines that old installs may
#        have added to shell profiles. ---
for profile in "$HOME/.zprofile" "$HOME/.zshrc" "$HOME/.bashrc" "$HOME/.bash_profile" "$HOME/.profile"; do
  remove_lines "$profile" "brew shellenv"
  remove_lines "$profile" "\.local/bin"
  remove_lines "$profile" "PNPM_HOME"
  remove_lines "$profile" "Library/pnpm"
  remove_lines "$profile" "\.pnpm-store"
  remove_lines "$profile" "NVM_DIR"
  remove_lines "$profile" "nvm\.sh"
  remove_lines "$profile" "fnm"
  remove_lines "$profile" "VOLTA_HOME"
  remove_lines "$profile" "\.volta"
done

# --- 9. Remove your stored Git name and email. ---
git config --global --unset user.name >/dev/null 2>&1 || true
git config --global --unset user.email >/dev/null 2>&1 || true

# --- 10. Remove Homebrew and everything it installed (Git, Vercel CLI, GitHub
#         CLI). This uses Homebrew's own uninstaller. ---
if command -v brew >/dev/null 2>&1; then
  curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/uninstall.sh -o /tmp/homebrew-uninstall.sh
  if NONINTERACTIVE=1 /bin/bash /tmp/homebrew-uninstall.sh -q; then
    echo "Homebrew und seine Werkzeuge wurden entfernt."
  else
    echo "Homebrew konnte nicht vollständig entfernt werden (möglicherweise wird euer Passwort benötigt)."
  fi
  rm -f /tmp/homebrew-uninstall.sh
else
  echo "Homebrew ist nicht installiert."
fi

echo
echo "Fertig. Vibe, alle Node.js- und pnpm-Versionen sowie die Entwickler-Werkzeuge"
echo "wurden entfernt. Öffnet ein neues Terminal-Fenster für einen sauberen Neustart."
echo
echo "Hinweis: macOS behält möglicherweise einen kleinen Eintrag unter „Zuletzt"
echo "benutzt“ für OpenCode. Er verschwindet von selbst und kann gefahrlos ignoriert werden."
