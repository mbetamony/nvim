return {
  "nvim-treesitter/nvim-treesitter",
  branch = "main",
  build = ":TSUpdate",
  config = function()
    local parsers = {
      "bash", "css", "diff", "html", "java", "javascript", "json", "jsonc",
      "kotlin", "lua", "luadoc", "markdown", "markdown_inline", "regex",
      "swift", "toml", "tsx", "typescript", "vim", "vimdoc", "xml", "yaml",
    }
    local ts = require("nvim-treesitter")
    vim.api.nvim_create_user_command("InstallParsers", function()
      ts.install(parsers):wait(300000)
    end, { desc = "Install missing syntax parsers synchronously" })
    if #vim.api.nvim_list_uis() > 0 then ts.install(parsers) end
    vim.api.nvim_create_autocmd("FileType", {
      callback = function(event)
        local lang = vim.treesitter.language.get_lang(event.match)
        if lang and vim.treesitter.language.add(lang) then
          vim.treesitter.start(event.buf, lang)
        end
      end,
    })
  end,
}
