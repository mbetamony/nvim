local function map(lhs, rhs, desc, buf, mode)
  vim.keymap.set(mode or "n", lhs, rhs, { desc = desc, buffer = buf, silent = true })
end

map("<Esc>", "<cmd>nohlsearch<cr>", "Clear search highlight")
map("<leader>bn", "<cmd>bnext<cr>", "Next buffer")
map("<leader>bp", "<cmd>bprevious<cr>", "Previous buffer")
map("<leader>bd", "<cmd>bdelete<cr>", "Close buffer")

map("-", "<cmd>Oil<cr>", "Open parent directory")
map("<leader>ff", function() Snacks.picker.files({ hidden = true }) end, "Files")
map("<leader>fg", function() Snacks.picker.grep({ hidden = true }) end, "Grep project")
map("<leader>fb", function() Snacks.picker.buffers() end, "Buffers")
map("<leader>fp", function() Snacks.picker.projects() end, "Projects in ~/sourcegit")
map("<leader>fh", function() Snacks.picker.help() end, "Help")
map("<leader>fv", function()
  Snacks.picker.files({
    title = "Brain notes",
    cwd = vim.fn.expand("~/Documents/brain"),
    ft = "md",
  })
end, "Vault notes")

map("<leader>cf", function()
  require("conform").format({ lsp_format = "fallback", timeout_ms = 3000 })
end, "Format now")
map("<leader>cF", function()
  vim.b.no_autoformat = not vim.b.no_autoformat
  vim.notify("Format on save: " .. (vim.b.no_autoformat and "off" or "filetype default"))
end, "Toggle autoformat")
map("<leader>ce", vim.diagnostic.open_float, "Line diagnostics")
map("<leader>fd", function() Snacks.picker.diagnostics() end, "Diagnostics")
map("[d", function() vim.diagnostic.jump({ count = -1, float = true }) end, "Previous diagnostic")
map("]d", function() vim.diagnostic.jump({ count = 1, float = true }) end, "Next diagnostic")

vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(event)
    local buf = event.buf
    local client = vim.lsp.get_client_by_id(event.data.client_id)
    if not client or client.name == "copilot" then return end
    map("gd", vim.lsp.buf.definition, "Definition", buf)
    map("grr", vim.lsp.buf.references, "References", buf)
    map("K", vim.lsp.buf.hover, "Hover", buf)
    map("<leader>ca", vim.lsp.buf.code_action, "Code action", buf, { "n", "x" })
    map("<leader>cr", vim.lsp.buf.rename, "Rename symbol", buf)
    map("<leader>ci", vim.lsp.buf.incoming_calls, "Incoming calls", buf)
    map("<leader>co", vim.lsp.buf.outgoing_calls, "Outgoing calls", buf)
  end,
})

local dap = require("dap")
local work = require("config.profile") == "work"
map("<leader>db", function() dap.toggle_breakpoint() end, "Toggle breakpoint")
map("<leader>dc", function() dap.continue() end, "Continue / launch")
map("<leader>dn", function() dap.step_over() end, "Step over")
map("<leader>di", function() dap.step_into() end, "Step into")
map("<leader>do", function() dap.step_out() end, "Step out")
map("<leader>dq", function() dap.terminate() end, "Terminate")
map("<leader>du", function() require("dapui").toggle() end, "Toggle debug UI")
map("<leader>de", function() require("dapui").eval() end, "Evaluate", nil, { "n", "x" })
map("<leader>dr", function()
  local ft = vim.bo.filetype
  if work and (ft == "java" or ft == "kotlin") then
    require("intellij-lsp.run").run_at_cursor(false) -- no_debug = false
  elseif not work and ft == "swift" and vim.fn.has("mac") == 1 then
    vim.cmd.XcodebuildBuildDebug()
  elseif not work and ft == "kotlin" then
    -- Mixed JVM builds can reuse the Java adapter, not the Kotlin LSP.
    local root = require("config.java").root(0)
    for _, client in ipairs(vim.lsp.get_clients({ name = "jdtls" })) do
      if client.config.root_dir == root then
        dap.run({ type = "java", name = "Attach JVM", request = "attach",
          cwd = root, hostName = "127.0.0.1", port = 5005 })
        return
      end
    end
    vim.notify("Open a Java file in this JVM project first (JDTLS required)", vim.log.levels.WARN)
  else
    dap.continue()
  end
end, "Debug project")
map("<leader>dt", function()
  if work and (vim.bo.filetype == "java" or vim.bo.filetype == "kotlin") then
    vim.cmd.IntellijLspTestDebug()
  elseif not work and vim.bo.filetype == "java" then
    require("jdtls").test_nearest_method()
  elseif not work and vim.bo.filetype == "swift" and vim.fn.has("mac") == 1 then
    require("xcodebuild.integrations.dap").debug_func_test()
  else
    vim.notify("No test debugger for this filetype", vim.log.levels.WARN)
  end
end, "Debug nearest test")

local agents = require("config.agents")
map("<leader>aa", agents.choose, "Choose CLI agent")
map("<leader>ap", agents.copy, "Copy file and line / selection", nil, { "n", "x" })
if work then
  map("<leader>as", "<cmd>Copilot status<cr>", "Copilot status")
end

map("<leader>gg", function() Snacks.lazygit({ cwd = vim.fs.root(0, ".git") or vim.fn.getcwd() }) end, "LazyGit")
return {
  git = function(buf)
    local gs = require("gitsigns")
    local function jump(key, direction)
      if vim.wo.diff then
        vim.cmd.normal({ vim.v.count1 .. key, bang = true })
      else
        gs.nav_hunk(direction)
      end
    end
    map("]c", function() jump("]c", "next") end, "Next hunk", buf)
    map("[c", function() jump("[c", "prev") end, "Previous hunk", buf)
    map("<leader>gp", gs.preview_hunk_inline, "Preview hunk inline", buf)
    map("<leader>gs", gs.stage_hunk, "Stage / unstage hunk", buf)
    map("<leader>gr", gs.reset_hunk, "Reset hunk", buf)
    map("<leader>gd", gs.diffthis, "Diff against index", buf)
    map("<leader>gb", gs.blame_line, "Blame line", buf)
    map("<leader>gs", function() gs.stage_hunk({ vim.fn.line("."), vim.fn.line("v") }) end,
      "Stage selection", buf, "x")
  end,
}
