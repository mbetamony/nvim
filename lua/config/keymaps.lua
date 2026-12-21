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

map("<leader>cf", function()
  require("conform").format({ lsp_format = "fallback", timeout_ms = 3000 })
end, "Format now")
map("<leader>cF", function()
  vim.b.no_autoformat = not vim.b.no_autoformat
  vim.notify("Format on save: " .. (vim.b.no_autoformat and "off" or "filetype default"))
end, "Toggle autoformat")
map("<leader>ce", vim.diagnostic.open_float, "Line diagnostics")
map("<leader>fd", function() Snacks.picker.diagnostics() end, "Diagnostics")
map("[d", function() vim.diagnostic.jump({ count = -1, float = true }) end, "Previous diagnostic")
map("]d", function() vim.diagnostic.jump({ count = 1, float = true }) end, "Next diagnostic")

vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(event)
    local buf = event.buf
    local client = vim.lsp.get_client_by_id(event.data.client_id)
    if not client or client.name == "copilot" then return end
    map("gd", vim.lsp.buf.definition, "Definition", buf)
    map("grr", vim.lsp.buf.references, "References", buf)
    map("K", vim.lsp.buf.hover, "Hover", buf)
    map("<leader>ca", vim.lsp.buf.code_action, "Code action", buf, { "n", "x" })
    map("<leader>cr", vim.lsp.buf.rename, "Rename symbol", buf)
    map("<leader>ci", vim.lsp.buf.incoming_calls, "Incoming calls", buf)
    map("<leader>co", vim.lsp.buf.outgoing_calls, "Outgoing calls", buf)
  end,
})
