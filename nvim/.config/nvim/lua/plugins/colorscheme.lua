return {
  {
    "LazyVim/LazyVim",
    opts = {
      -- Use the colorscheme command instead of LazyVim's default tokyonight.load(),
      -- which forces dark mode at startup and disables Neovim 0.13's live
      -- OSC 11 / DEC mode 2031 background detection.
      colorscheme = "tokyonight",
    },
  },
}
