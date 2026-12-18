-- Default terminal surfaces matching Rex (merino-dark / alpine-milk) and clean
-- neutral fallbacks on SSH remotes until an OSC 11 reply reports the exact bg.
local term_bg = {
  dark = "#0d1117",
  light = "#fafafa",
}

vim.g.markview_dark_bg = term_bg.dark
vim.g.markview_light_bg = term_bg.light

local function parse_osc11_channel(hex)
  local len = #hex
  if len < 1 or len > 4 then
    return nil
  end
  local val = tonumber(hex, 16)
  if not val then
    return nil
  end
  return val / ((16 ^ len) - 1)
end

-- Passively track OSC 11 background replies (local Rex and SSH remotes) so
-- Markview's blended surfaces adapt to whatever terminal background is active.
vim.api.nvim_create_autocmd("TermResponse", {
  group = vim.api.nvim_create_augroup("dotfiles_term_bg", { clear = true }),
  callback = function(ev)
    local seq = type(ev.data) == "table" and ev.data.sequence or vim.v.termresponse
    if type(seq) ~= "string" then
      return
    end

    local r, g, b = seq:match("\027%]11;rgb:(%x+)/(%x+)/(%x+)")
    if not r then
      return
    end

    local rr, gg, bb = parse_osc11_channel(r), parse_osc11_channel(g), parse_osc11_channel(b)
    if not (rr and gg and bb) then
      return
    end

    local hex = string.format(
      "#%02x%02x%02x",
      math.floor(rr * 255 + 0.5),
      math.floor(gg * 255 + 0.5),
      math.floor(bb * 255 + 0.5)
    )
    local luminance = (0.299 * rr) + (0.587 * gg) + (0.114 * bb)
    local mode = luminance < 0.5 and "dark" or "light"

    if term_bg[mode] == hex then
      return
    end

    term_bg[mode] = hex
    vim.g["markview_" .. mode .. "_bg"] = hex

    if vim.startswith(vim.g.colors_name or "", "tokyonight") then
      vim.schedule(function()
        vim.cmd.colorscheme("tokyonight")
      end)
    end
  end,
})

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
  {
    "folke/tokyonight.nvim",
    opts = function(_, opts)
      opts.transparent = true
      opts.styles = vim.tbl_deep_extend("force", opts.styles or {}, {
        sidebars = "transparent",
        floats = "transparent",
      })

      local prev = opts.on_highlights
      opts.on_highlights = function(hl, c)
        if prev then
          prev(hl, c)
        end

        local util = require("tokyonight.util")
        local is_light = vim.o.background == "light"
        local base = is_light and term_bg.light or term_bg.dark
        local code_bg = util.blend(c.fg, is_light and 0.05 or 0.06, base)
        local inline_bg = util.blend(c.fg, is_light and 0.09 or 0.11, base)

        -- Keep CursorLine and Markdown code surfaces subtly elevated above the
        -- real terminal bg instead of Tokyonight's opaque palette or Markview's
        -- hardcoded Catppuccin fallbacks when Normal.bg is nil.
        hl.CursorLine = { bg = code_bg }
        hl.MarkviewCode = { bg = code_bg }
        hl.MarkviewInlineCode = { bg = inline_bg, fg = c.blue }
        hl["@markup.raw.markdown_inline"] = { bg = inline_bg, fg = c.blue }
      end
    end,
  },
}
