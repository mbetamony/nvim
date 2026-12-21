local group = vim.api.nvim_create_augroup("Editor", { clear = true })

vim.api.nvim_create_autocmd("TextYankPost", {
  group = group,
  callback = function() vim.hl.on_yank() end,
})

-- Check just the active file while idle. Never discard a modified buffer.
vim.api.nvim_create_autocmd({ "FocusGained", "BufEnter", "CursorHold", "TermLeave", "TermClose" }, {
  group = group,
  callback = function(event)
    if vim.fn.getcmdwintype() ~= "" or vim.fn.mode():match("^[cR!]") then return end
    if event.event == "CursorHold" or event.event == "BufEnter" then
      local buf = event.buf
      if vim.bo[buf].buftype == "" and not vim.bo[buf].modified then
        vim.cmd("checktime " .. buf)
      end
    else
      vim.cmd.checktime()
    end
  end,
})

vim.api.nvim_create_autocmd("FileType", {
  group = group,
  pattern = "markdown",
  callback = function()
    vim.wo.wrap = true
    vim.wo.linebreak = true
  end,
})
