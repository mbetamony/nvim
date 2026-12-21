local M = {}
local vault = vim.fs.normalize("~/Documents/brain")
local agents = require("config.profile") == "work" and { "cursor-agent", "copilot" } or { "claude", "codex" }

function M.in_vault(path)
  local real = vim.uv.fs_realpath(path) or vim.fs.normalize(path)
  return real == vault or vim.startswith(real, vault .. "/")
end

local function root()
  return vim.fs.root(0, ".git") or vim.fn.getcwd()
end

function M.choose()
  local cwd = root()
  if M.in_vault(vim.api.nvim_buf_get_name(0)) or M.in_vault(cwd) then
    vim.notify("Switch to a project buffer before launching an agent", vim.log.levels.WARN)
    return
  end
  vim.ui.select(agents, { prompt = "Agent · " .. vim.fs.basename(cwd) }, function(agent)
    if not agent then return end
    if vim.fn.executable(agent) == 0 then
      vim.notify(agent .. " is not on PATH", vim.log.levels.WARN)
      return
    end
    if vim.env.TMUX and vim.fn.executable("tmux") == 1 then
      vim.system({ "tmux", "split-window", "-h", "-c", cwd, agent }, { text = true }, function(result)
        if result.code ~= 0 then
          vim.schedule(function() vim.notify(result.stderr, vim.log.levels.ERROR) end)
        end
      end)
    else
      Snacks.terminal.toggle({ agent }, { cwd = cwd, win = { position = "float" } })
    end
  end)
end

-- Copy context only; never inject text into an agent's input.
function M.copy()
  local file = vim.api.nvim_buf_get_name(0)
  if file == "" or vim.bo.buftype ~= "" then return end
  local path = vim.fs.relpath(root(), file) or file
  local text = path .. "#L" .. vim.fn.line(".")
  local mode = vim.fn.mode()
  if mode == "v" or mode == "V" or mode == "\22" then
    local a, b = vim.fn.getpos("v"), vim.fn.getpos(".")
    local lines = vim.fn.getregion(a, b, { type = mode })
    text = ("%s#L%d-L%d\n```%s\n%s\n```"):format(
      path, math.min(a[2], b[2]), math.max(a[2], b[2]), vim.bo.filetype, table.concat(lines, "\n")
    )
  end
  vim.fn.setreg("+", text)
  vim.notify("Copied context: " .. path)
end

return M
