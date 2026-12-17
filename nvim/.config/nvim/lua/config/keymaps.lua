-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here

-- Copy to system clipboard (uses native OSC 52 automatically over SSH)
vim.keymap.set({ "n", "x" }, "<leader>y", '"+y', { desc = "Yank to system clipboard" })
vim.keymap.set("n", "<leader>yy", '"+yy', { desc = "Yank line to system clipboard" })

vim.keymap.set("n", "<leader>s?", "?", { desc = "Search backward" })

vim.keymap.set("n", "?", function()
  vim.api.nvim_set_hl(0, "DotfilesCheatsheetHeading", { bold = true, underline = true, default = true })
  vim.api.nvim_set_hl(0, "DotfilesCheatsheetKey", { bold = true, default = true })

  local lines = {
    "  Press keys in order. Scroll with j / k.",
    "  Close with q, ? or Esc.",
    "",
    "  FIND FILES & BUFFERS",
    "  Space, Space  Find files in project",
    "  Space, f, F   Find files in current directory",
    "  Space, f, g   Find Git-tracked files",
    "  Space, f, r   Recent files",
    "  Space, f, p   Switch project",
    "  Space, f, c   Find Neovim config files",
    "  Space, e      File explorer",
    "  -             Edit parent directory (Oil)",
    "  Space, ,      Switch buffer",
    "  Space, b, d   Close buffer",
    "  Space, H / h  Harpoon add / menu (Space, 1-5 jump)",
    "",
    "  SEARCH",
    "  Space, /      Search text in project",
    "  Space, s, G   Search text in current directory",
    "  Space, s, w   Search word under cursor",
    "  Space, s, b   Search lines in current buffer",
    "  Space, s, s   Find symbol in current buffer",
    "  Space, s, R   Resume last picker",
    "  Space, s, r   Search and replace",
    "  Space, s, ?   Search backward in file",
    "",
    "  IN THE SNACKS PICKER",
    "  Enter         Open selection",
    "  Ctrl-s        Open in horizontal split",
    "  Ctrl-v        Open in vertical split",
    "  Alt-p         Toggle preview",
    "",
    "  CODE & GIT",
    "  Space, c, f   Format buffer",
    "  Space, c, d   Line diagnostics",
    "  Space, x, x   Diagnostics list",
    "  Space, g, g   Lazygit",
    "  Space, g, s   Git status",
    "",
    "  TOOLS & HELP",
    "  Space, f, t   Terminal",
    "  Space, s, k   Search all keymaps",
    "  Space, s, h   Search help pages",
    "  Space         Show available shortcuts",
  }
  local buf = vim.api.nvim_create_buf(false, true)
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
  local ns = vim.api.nvim_create_namespace("dotfiles-cheatsheet")
  for i, line in ipairs(lines) do
    local group, end_col
    if line:match("^  [A-Z][A-Z &]+$") then
      group, end_col = "DotfilesCheatsheetHeading", #line
    elseif i > 2 then
      local separator = line:find("  ", 3, true)
      if separator then
        group, end_col = "DotfilesCheatsheetKey", separator - 1
      end
    end
    if group then
      vim.api.nvim_buf_set_extmark(buf, ns, i - 1, 2, { end_col = end_col, hl_group = group })
    end
  end
  vim.bo[buf].modifiable = false
  vim.bo[buf].bufhidden = "wipe"

  local width = math.max(1, math.min(64, vim.o.columns - 4))
  local height = math.max(1, math.min(#lines, vim.o.lines - 4))
  local win = vim.api.nvim_open_win(buf, true, {
    relative = "editor",
    width = width,
    height = height,
    col = math.max(0, math.floor((vim.o.columns - width) / 2)),
    row = math.max(0, math.floor((vim.o.lines - height) / 2) - 1),
    style = "minimal",
    border = "rounded",
    title = { { " Shortcuts ", "DotfilesCheatsheetHeading" } },
    title_pos = "center",
  })
  vim.wo[win].wrap = true
  for _, key in ipairs({ "q", "?", "<Esc>" }) do
    vim.keymap.set("n", key, "<cmd>close<cr>", { buffer = buf, silent = true })
  end
end, { desc = "Show shortcuts cheatsheet" })
