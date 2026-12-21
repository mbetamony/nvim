local home = require("config.profile") == "home"
return {
  {
    "mfussenegger/nvim-jdtls",
    cond = home,
    dependencies = { "mfussenegger/nvim-dap", "neovim/nvim-lspconfig" },
    config = function()
      vim.api.nvim_create_autocmd("FileType", {
        pattern = "java",
        callback = function(event) require("config.java").start(event.buf) end,
      })
    end,
  },
  {
    "wojciech-kulik/xcodebuild.nvim",
    cond = home and vim.fn.has("mac") == 1,
    ft = { "swift", "objc", "objcpp" },
    cmd = { "XcodebuildSetup", "XcodebuildPicker", "XcodebuildBuildDebug" },
    dependencies = { "MunifTanjim/nui.nvim", "folke/snacks.nvim", "mfussenegger/nvim-dap" },
    config = function()
      require("xcodebuild").setup({})
      require("xcodebuild.integrations.dap").setup()
    end,
  },
}
