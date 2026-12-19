# dotfiles

Personal dotfiles **(macOS-first)** managed with [GNU stow](https://www.gnu.org/software/stow/).

## Layout

Each config is its own package directory at the repo root; stow symlinks it into `$HOME`.

```
.
├── zsh/                          → ~/.zshrc, ~/.zprofile
├── git/                          → ~/.gitconfig
├── nvim/                         → ~/.config/nvim/
├── ghostty/                      → ~/.config/ghostty/
├── aerospace/                    → ~/.config/aerospace/ (macOS only)
├── linearmouse/                  → ~/.config/linearmouse/
├── tmux/                         → ~/.config/tmux/
├── starship/                     → ~/.config/starship.toml
├── spaceman/                     → ~/Library/Application Support/Spaceman/config.toml
├── Brewfile                      → Homebrew packages (not stowed)
├── install.sh                    → Full bootstrap (not stowed)
├── macos.sh                      → macOS `defaults` (not stowed)
├── justfile                      → Task runner shortcuts (not stowed)
└── README.md                     → Docs (not stowed)
```

Not tracked (machine-local, copy manually if needed):
- `~/.config/lazygit/` — lazygit config/state (aliases pass `-ucd ~/.config/lazygit/`)
- `~/.zshrc.local` — generated blocks (Bun, pnpm, Kiri); sourced by `.zshrc` if present
- `~/.gitconfig-university` — referenced by the `includeIf` in `git/.gitconfig`
- *OpenMono Nerd* font — not in Homebrew; install manually for Ghostty
- `~/Library/Application Support/Spaceman/` (except `config.toml`) — Spaceman state/logs (`parked-windows.json`, `agent.log`, `journal.jsonl`, …); only `config.toml` is stowed, with `--no-folding`

## Getting started

### Automated (new Mac)

```sh
git clone https://github.com/pablomunoz/dotfiles ~/.local/share/dotfiles
cd ~/.local/share/dotfiles
./install.sh        # Xcode CLT → brew bundle → backup + stow → fnm/corepack → macos.sh
```

### Manual

```sh
cd ~/.local/share/dotfiles
brew bundle

# Back up existing files stow would collide with
mkdir -p ~/.dotfiles-backup
for f in ~/.zshrc ~/.zprofile ~/.gitconfig ~/.config/nvim ~/.config/ghostty \
         ~/.config/tmux ~/.config/starship.toml ~/.config/aerospace \
         ~/.config/linearmouse \
         "$HOME/Library/Application Support/Spaceman/config.toml"; do
  [ -e "$f" ] && [ ! -L "$f" ] && mv "$f" ~/.dotfiles-backup/
done

# Deploy
stow -t ~ zsh git nvim ghostty tmux starship linearmouse aerospace  # aerospace: macOS only
stow --no-folding -t ~ spaceman  # only config.toml; rest of the Spaceman dir is machine-local state

# Node: fnm is canonical (no brew node/pnpm)
fnm install --lts && fnm default lts-latest && corepack enable

# macOS defaults
./macos.sh
```

## Cheatsheet

`just` wraps the common commands (`just stow`, `just unstow`, `just bundle`, `just macos`, `just nvim-sync`):

```sh
stow -t ~ zsh git nvim ghostty tmux starship linearmouse aerospace  # deploy all
stow --no-folding -t ~ spaceman  # deploy Spaceman config only (don't symlink its state dir)
stow -t ~ git                # deploy one package
stow -D -t ~ nvim            # unstow one package
stow -R -t ~ nvim            # re-stow
stow -n -t ~ nvim            # dry run
brew bundle                  # install/upgrade packages
brew bundle check            # verify Brewfile matches machine
```

## Adding a new config

```sh
mkdir -p <name>/<path-under-home>
# place files in <name>/<path-under-home>
stow -t ~ <name>
```

Example:

```sh
mkdir -p kitty/.config/kitty
cp ~/.config/kitty/kitty.conf kitty/.config/kitty/
stow -t ~ kitty
```

## Acknowledgements

Previously managed with [chezmoi](https://www.chezmoi.io/). Migrated to stow for simplicity and reduced dependencies.
