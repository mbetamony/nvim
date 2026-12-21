return {
  "JetBrains/intellij-lsp.nvim",
  cond = require("config.profile") == "work",
  -- Build import must run even when starting in a project with no buffer.
  lazy = false,
  dependencies = { "mfussenegger/nvim-dap", "neovim/nvim-lspconfig" },
  opts = {
    colorscheme = false,
    git = false,
    keymaps = false,
    references = false,
    autotrigger = false,
    word_triggers = false,
    completeopt = false,
    enter_accepts_completion = false,
    format_on_save = false,
    run = true,
    test = true,
    debug = true,
  },
}
