return {
  "zbirenbaum/copilot.lua",
  cond = require("config.profile") == "work",
  cmd = "Copilot",
  event = "InsertEnter",
  opts = {
    panel = { enabled = false },
    suggestion = {
      enabled = true,
      auto_trigger = true,
      hide_during_completion = true,
      keymap = {
        accept = "<C-l>",
        dismiss = "<C-]>",
        next = false,
        prev = false,
      },
    },
    should_attach = function(buf)
      local name = vim.api.nvim_buf_get_name(buf)
      return vim.bo[buf].buflisted and vim.bo[buf].buftype == "" and name ~= ""
        and not require("config.agents").in_vault(name)
    end,
  },
  config = function(_, opts)
    require("copilot").setup(opts)
    vim.api.nvim_create_autocmd("User", {
      pattern = { "BlinkCmpMenuOpen", "BlinkCmpMenuClose" },
      callback = function(event)
        vim.b.copilot_suggestion_hidden = event.match == "BlinkCmpMenuOpen"
      end,
    })
  end,
}
