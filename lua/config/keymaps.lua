local function map(lhs, rhs, desc, buf, mode)
  vim.keymap.set(mode or "n", lhs, rhs, { desc = desc, buffer = buf, silent = true })
end

map("<Esc>", "<cmd>nohlsearch<cr>", "Clear search highlight")
map("<leader>bn", "<cmd>bnext<cr>", "Next buffer")
map("<leader>bp", "<cmd>bprevious<cr>", "Previous buffer")
map("<leader>bd", "<cmd>bdelete<cr>", "Close buffer")

map("-", "<cmd>Oil<cr>", "Open parent directory")
map("<leader>ff", function() Snacks.picker.files({ hidden = true }) end, "Files")
map("<leader>fg", function() Snacks.picker.grep({ hidden = true }) end, "Grep project")
map("<leader>fb", function() Snacks.picker.buffers() end, "Buffers")
map("<leader>fp", function() Snacks.picker.projects() end, "Projects in ~/sourcegit")
map("<leader>fh", function() Snacks.picker.help() end, "Help")
map("<leader>fv", function()
  Snacks.picker.files({
    title = "Brain notes",
    cwd = vim.fn.expand("~/Documents/brain"),
    ft = "md",
  })
end, "Vault notes")
