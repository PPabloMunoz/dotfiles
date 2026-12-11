-- Plugins deliberately disabled because an already-installed tool covers
-- the same job. Each entry also kills its LazyVim default keymaps.
return {
  -- Browser markdown preview replaced by render-markdown.nvim (in-editor)
  {
    "iamcco/markdown-preview.nvim",
    enabled = false,
    keys = {
      { "<leader>cp", false },
    },
  },

  -- Search/replace panel replaced by fff live_grep + :%s (inccommand preview)
  {
    "MagicDuck/grug-far.nvim",
    enabled = false,
    keys = {
      { "<leader>sr", false },
    },
  },

  -- Diagnostics list replaced by the Snacks diagnostics picker + quickfix
  {
    "folke/trouble.nvim",
    enabled = false,
    keys = {
      { "<leader>xx", false },
      { "<leader>xX", false },
      { "<leader>xL", false },
      { "<leader>xQ", false },
      { "<leader>xt", false },
      { "<leader>xT", false },
    },
  },

  -- todo-comments stays, but its Trouble-backed list keys are dead now
  -- (its ]t/[t jump keys remain)
  {
    "folke/todo-comments.nvim",
    keys = {
      { "<leader>xt", false },
      { "<leader>xT", false },
    },
  },

  -- Sessions are handled by tmux + AeroSpace, not from inside Neovim
  {
    "folke/persistence.nvim",
    enabled = false,
    keys = {
      { "<leader>qs", false },
      { "<leader>qS", false },
      { "<leader>ql", false },
      { "<leader>qd", false },
    },
  },
}
