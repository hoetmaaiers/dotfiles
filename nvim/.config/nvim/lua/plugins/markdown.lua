return {
  {
    "mfussenegger/nvim-lint",
    optional = true,
    opts = function(_, opts)
      opts.linters_by_ft = opts.linters_by_ft or {}
      opts.linters_by_ft.markdown = {}
    end,
  },
  {
    "MeanderingProgrammer/render-markdown.nvim",
    enabled = false,
  },
  {
    "OXY2DEV/markview.nvim",
    lazy = false,
    priority = 49,
    opts = {
      preview = {
        icon_provider = "mini",
        modes = { "n", "no", "c", "i" },
        hybrid_modes = { "n", "i" },
      },
    },
    keys = {
      { "<leader>um", "<cmd>Markview toggle<cr>", ft = { "markdown", "markdown.mdx" }, desc = "Toggle Markview" },
    },
  },
  {
    "folke/snacks.nvim",
    opts = {
      image = {
        enabled = true,
      },
    },
  },
  {
    "bullets-vim/bullets.vim",
    ft = { "markdown", "markdown.mdx", "text", "gitcommit" },
    init = function()
      vim.g.bullets_enabled_file_types = { "markdown", "markdown.mdx", "text", "gitcommit" }
    end,
  },
  {
    "HakonHarnes/img-clip.nvim",
    cmd = "PasteImage",
    ft = { "markdown", "markdown.mdx" },
    opts = {},
    keys = {
      { "<leader>ci", "<cmd>PasteImage<cr>", ft = { "markdown", "markdown.mdx" }, desc = "Paste Image" },
    },
  },
}
