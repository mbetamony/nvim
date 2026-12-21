local function web(buf)
  if vim.fs.root(buf, { "biome.json", "biome.jsonc", ".biome.json", ".biome.jsonc" }) then
    return { "biome" }
  end
  return { "prettierd" }
end

return {
  {
    "stevearc/conform.nvim",
    opts = {
      formatters_by_ft = {
        javascript = web, javascriptreact = web, typescript = web, typescriptreact = web,
        json = web, jsonc = web, css = web,
        html = { "prettierd" }, yaml = { "prettierd" }, markdown = { "prettierd" },
        lua = { "stylua" }, sh = { "shfmt" }, bash = { "shfmt" },
        toml = { "taplo" },
      },
      format_on_save = function(buf)
        local ft = vim.bo[buf].filetype
        if vim.b[buf].no_autoformat or ft == "markdown" or vim.bo[buf].buftype ~= "" then return end
        local use_lsp = ft == "java" or ft == "kotlin" or ft == "swift"
        return { timeout_ms = 1500, lsp_format = use_lsp and "fallback" or "never" }
      end,
    },
  },
  {
    "mfussenegger/nvim-lint",
    config = function()
      local lint = require("lint")
      lint.linters_by_ft = { sh = { "shellcheck" }, bash = { "shellcheck" } }
      vim.api.nvim_create_autocmd({ "BufReadPost", "BufWritePost" }, {
        callback = function()
          if lint.linters_by_ft[vim.bo.filetype] and vim.fn.executable("shellcheck") == 1 then
            lint.try_lint()
          end
        end,
      })
    end,
  },
}
