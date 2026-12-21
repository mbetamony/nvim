return {
  "rcarriga/nvim-dap-ui",
  dependencies = { "mfussenegger/nvim-dap", "nvim-neotest/nvim-nio" },
  config = function()
    local dap, ui = require("dap"), require("dapui")
    ui.setup()
    dap.listeners.after.event_initialized.editor = function() ui.open() end
    dap.listeners.before.event_terminated.editor = function() ui.close() end
    dap.listeners.before.event_exited.editor = function() ui.close() end
  end,
}
