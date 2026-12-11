return {
  -- single scheme everywhere (Ghostty/tmux/Starship): drop LazyVim's
  -- bundled catppuccin so it is not installed at all
  { "catppuccin/nvim", enabled = false },

  -- Configure LazyVim to load tokyonight-night (plugin spec ships with LazyVim)
  {
    "LazyVim/LazyVim",
    opts = {
      colorscheme = "tokyonight-night",
    },
  },
}
