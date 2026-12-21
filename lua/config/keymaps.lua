local function map(lhs, rhs, desc, buf, mode)
  vim.keymap.set(mode or "n", lhs, rhs, { desc = desc, buffer = buf, silent = true })
end

map("<Esc>", "<cmd>nohlsearch<cr>", "Clear search highlight")
map("<leader>bn", "<cmd>bnext<cr>", "Next buffer")
map("<leader>bp", "<cmd>bprevious<cr>", "Previous buffer")
map("<leader>bd", "<cmd>bdelete<cr>", "Close buffer")
