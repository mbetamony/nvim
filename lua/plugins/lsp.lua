local servers = {
  vtsls = "vtsls",
  eslint = "vscode-eslint-language-server",
  yamlls = "yaml-language-server",
  jsonls = "vscode-json-language-server",
  taplo = "taplo",
  lua_ls = "lua-language-server",
}
local tools = {
  "vtsls", "eslint-lsp", "yaml-language-server", "json-lsp", "taplo",
  "lua-language-server", "prettierd", "biome", "stylua", "shfmt", "shellcheck",
}

return {
  {
    "mason-org/mason.nvim",
    priority = 800,
    opts = {},
  },
  {
    "WhoIsSethDaniel/mason-tool-installer.nvim",
    dependencies = { "mason-org/mason.nvim" },
    opts = {
      ensure_installed = tools,
      auto_update = false,
      run_on_start = #vim.api.nvim_list_uis() > 0,
    },
  },
  {
    "neovim/nvim-lspconfig",
    dependencies = { "saghen/blink.cmp", "b0o/SchemaStore.nvim", "mason-org/mason.nvim" },
    config = function()
      vim.diagnostic.config({ severity_sort = true, virtual_text = { source = "if_many" } })
      vim.lsp.config("*", { capabilities = require("blink.cmp").get_lsp_capabilities() })
      local function enable_servers()
        for name, executable in pairs(servers) do
          if vim.fn.executable(executable) == 1 then vim.lsp.enable(name) end
        end
      end
      enable_servers()
      vim.api.nvim_create_autocmd("User", {
        pattern = "MasonToolsUpdateCompleted",
        callback = enable_servers,
      })
    end,
  },
}
