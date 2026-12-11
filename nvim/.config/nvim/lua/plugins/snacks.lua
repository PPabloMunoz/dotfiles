return {
  -- no buffer tabs: buffers are not used as tabs here
  { "akinsho/bufferline.nvim", enabled = false },

  -- no buffer picker either
  {
    "folke/snacks.nvim",
    keys = {
      { "<leader>,", false },
      { "<leader>fb", false },
      { "<leader>fB", false },
    },
  },
}
