-- Parsers are installed/updated by nvim-treesitter itself (this replaces
-- the old install-treesitter-parsers.sh). Extend LazyVim's defaults.
return {
  "nvim-treesitter/nvim-treesitter",
  opts = function(_, opts)
    vim.list_extend(opts.ensure_installed, {
      "bash",
      "dart",
      "go",
      "java",
      "javascript",
      "latex",
      "sql",
      "tsx",
      "typescript",
    })
  end,
}
