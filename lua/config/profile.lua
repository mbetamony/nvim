local profile = vim.env.NVIM_PROFILE
local path = vim.fn.stdpath("config") .. "/lua/local.lua"
if not profile and vim.fn.filereadable(path) == 1 then
  local ok, settings = pcall(dofile, path)
  if ok and type(settings) == "table" then
    profile = settings.profile
  else
    vim.notify("Could not load lua/local.lua; using home", vim.log.levels.WARN)
  end
end
if profile and profile ~= "home" and profile ~= "work" then
  vim.notify("Unknown Neovim profile; using home", vim.log.levels.WARN)
  profile = nil
end
return profile or "home"
