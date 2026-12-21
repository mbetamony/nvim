local path = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.uv.fs_stat(path) then
  local result = vim.fn.system({
    "git", "clone", "--filter=blob:none", "--branch=stable",
    "https://github.com/folke/lazy.nvim.git", path,
  })
  if vim.v.shell_error ~= 0 then error("lazy.nvim bootstrap failed: " .. result) end
end
vim.opt.rtp:prepend(path)

require("lazy").setup({
  spec = { { import = "plugins" }, { import = "profiles" } },
  local_spec = false,
  change_detection = { notify = false },
  install = { colorscheme = { "tokyonight", "habamax" } },
})
