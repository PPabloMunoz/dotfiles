#!/usr/bin/env bash
# Bootstrap a new Mac: Xcode CLT -> Homebrew -> Brewfile -> stow ->
# fnm/pnpm -> macOS defaults. Idempotent-ish; safe to re-run.
# Manual equivalents are documented in README.md.
set -euo pipefail

cd "$(dirname "$0")"
DOTFILES="$PWD"
BACKUP="$HOME/.dotfiles-backup/$(date +%Y%m%d%H%M%S)"

[ "$(uname -s)" = "Darwin" ] || { echo "macOS only" >&2; exit 1; }

# 1. Xcode Command Line Tools
if ! xcode-select -p >/dev/null 2>&1; then
  echo "Installing Xcode Command Line Tools…"
  xcode-select --install
  echo "Re-run this script once the installer finishes."
  exit 0
fi

# 2. Homebrew
if ! command -v brew >/dev/null 2>&1; then
  echo "Installing Homebrew…"
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi
if [ -x /opt/homebrew/bin/brew ]; then
  eval "$(/opt/homebrew/bin/brew shellenv)"
elif [ -x /usr/local/bin/brew ]; then
  eval "$(/usr/local/bin/brew shellenv)"
fi

# 3. Packages
echo "Installing Brewfile packages…"
brew bundle

# 4. Back up real (non-symlink) files stow would collide with
backup_if_real() {
  local target="$1"
  if [ -e "$target" ] && [ ! -L "$target" ]; then
    mkdir -p "$BACKUP"
    echo "Backing up $target -> $BACKUP/"
    mv "$target" "$BACKUP/"
  fi
}
for f in ~/.zshrc ~/.zprofile ~/.gitconfig ~/.config/nvim ~/.config/ghostty \
         ~/.config/tmux ~/.config/starship.toml ~/.config/aerospace \
         ~/.config/linearmouse \
         "$HOME/Library/Application Support/Spaceman/config.toml"; do
  backup_if_real "$f"
done

# 5. Deploy configs (lazygit intentionally NOT stowed — machine-local, see README)
echo "Stowing packages…"
stow -t "$HOME" zsh git nvim ghostty tmux starship linearmouse aerospace
# Spaceman separately with --no-folding: symlink only config.toml, so the rest of
# ~/Library/Application Support/Spaceman/ (logs, window state) stays machine-local
stow --no-folding -t "$HOME" spaceman

# 6. Node via fnm + pnpm via corepack
if command -v fnm >/dev/null 2>&1; then
  eval "$(fnm env)"
  fnm install --lts
  fnm default lts-latest
  corepack enable
fi

# 7. macOS defaults
./macos.sh

# 8. Hints for machine-local files (never tracked)
[ -f "$HOME/.gitconfig-university" ] || echo "
NOTE: ~/.gitconfig-university not found (needed by git/.gitconfig includeIf).
Create it with your university identity, e.g.:
  [user]
      email = you@uni.org
      name = Pablo Muñoz
      signingkey = ~/.ssh/id_ed25519_university
"
echo "NOTE: install the 'OpenMono Nerd' font manually (not in Homebrew) for Ghostty."

echo "Done. Open a new terminal (or run: source ~/.zshrc)."
