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
-- Installation is not activation. Only nvim-jdtls starts the home Java server.
if require("config.profile") == "home" then
  vim.list_extend(tools, { "jdtls", "java-debug-adapter", "java-test", "kotlin-lsp" })
  -- Both bundles use this binary name. Always select Mason's Kotlin distribution.
  servers.kotlin_lsp = vim.fn.stdpath("data") .. "/mason/bin/intellij-server"
  if vim.fn.has("mac") == 1 then servers.sourcekit = "sourcekit-lsp" end
end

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
      if servers.kotlin_lsp then
        vim.lsp.config("kotlin_lsp", { cmd = { servers.kotlin_lsp, "--stdio" } })
      end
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
