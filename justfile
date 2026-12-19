# Dotfiles tasks — run `just` (installed via Brewfile)
# Manual equivalents: see README.md

default:
    @just --list

# Full bootstrap on a new Mac
install:
    ./install.sh

# Deploy all stow packages to $HOME
stow:
    stow -t ~ zsh git nvim ghostty tmux starship linearmouse aerospace
    stow --no-folding -t ~ spaceman

# Remove all stow symlinks
unstow:
    stow -D -t ~ zsh git nvim ghostty tmux starship linearmouse aerospace
    stow -D --no-folding -t ~ spaceman

# Re-stow a single package (usage: just restow nvim)
restow pkg:
    stow -R -t ~ {{pkg}}

# Install/upgrade Brewfile packages
bundle:
    brew bundle

# Check Brewfile is satisfied
bundle-check:
    brew bundle check

# Apply macOS defaults
macos:
    ./macos.sh

# Sync Neovim plugins
nvim-sync:
    nvim --headless -c 'lua vim.pack.update(nil, { force = true })' -c qa

# Build Treesitter parsers for nvim queries/ (machine-local .so files)
nvim-parsers:
    ./nvim/.config/nvim/scripts/build-parsers.sh
