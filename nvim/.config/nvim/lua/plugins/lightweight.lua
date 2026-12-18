return {
  -- Trim heavy UI chrome; rely on native cmdline, snacks.notifier, and harpoon2
  { "akinsho/bufferline.nvim", enabled = false },
  { "folke/noice.nvim", enabled = false },

  -- Wide centered bottom floating bar instead of bottom-right helix box
  {
    "folke/which-key.nvim",
    opts = {
      preset = "modern",
    },
  },

  -- Edit directories like a Vim buffer (lazy-loaded on `-` or `:Oil`)
  {
    "stevearc/oil.nvim",
    cmd = "Oil",
    keys = {
      { "-", "<cmd>Oil<cr>", desc = "Open parent directory (Oil)" },
    },
    opts = {
      default_file_explorer = false,
      view_options = {
        show_hidden = true,
      },
    },
  },
}
