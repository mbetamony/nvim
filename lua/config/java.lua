local M = {}
local runtimes = {}
local server_jdk

-- Resolve once, on the first home Java buffer. -F prevents substituting the
-- default VM for an absent version (e.g. advertising 21 as Java 8).
local function java_home(version)
  if vim.fn.has("mac") == 1 then
    local result = vim.system({ "/usr/libexec/java_home", "-F", "-v", version }, { text = true }):wait()
    if result.code == 0 then return vim.trim(result.stdout) end
  else
    return vim.env["JAVA" .. (version == "1.8" and "8" or version) .. "_HOME"]
  end
end

for _, version in ipairs({ "1.8", "11", "17", "21" }) do
  local path = java_home(version)
  if path and vim.fn.executable(path .. "/bin/javac") == 1 then
    table.insert(runtimes, { name = "JavaSE-" .. version, path = path, default = version == "21" })
    if version == "21" then server_jdk = path end
  end
end
if not server_jdk then
  server_jdk = vim.fn.has("mac") == 1 and java_home("21+") or vim.env.JAVA_HOME
  local release = server_jdk and server_jdk .. "/release"
  local version = release and vim.fn.filereadable(release) == 1
    and table.concat(vim.fn.readfile(release), "\n"):match('JAVA_VERSION="(%d+)')
  if not version or tonumber(version) < 21 then server_jdk = nil end
end

local function bundles()
  local share = vim.fn.stdpath("data") .. "/mason/share/"
  local jars = { share .. "java-debug-adapter/com.microsoft.java.debug.plugin.jar" }
  for _, file in ipairs(vim.fn.glob(share .. "java-test/*.jar", false, true)) do
    local name = vim.fs.basename(file)
    if name ~= "com.microsoft.java.test.runner-jar-with-dependencies.jar"
      and name ~= "jacocoagent.jar" and name ~= "com.microsoft.java.test.plugin.jar" then
      table.insert(jars, file)
    end
  end
  return vim.tbl_filter(function(path) return vim.fn.filereadable(path) == 1 end, jars)
end

function M.root(buf)
  return vim.fs.root(buf, { "settings.gradle", "settings.gradle.kts", "gradlew", "mvnw" })
    or vim.fs.root(buf, { "pom.xml", "build.gradle", "build.gradle.kts", ".git" })
    or vim.fs.dirname(vim.api.nvim_buf_get_name(buf))
end

function M.start(buf)
  if not server_jdk then
    vim.notify("JDTLS needs a registered JDK 21+ or JAVA_HOME pointing to one", vim.log.levels.ERROR)
    return
  end
  if vim.fn.executable("jdtls") == 0 then
    vim.notify("Run :MasonToolsInstall then reopen Java", vim.log.levels.WARN)
    return
  end
  local root = M.root(buf)
  if not root or root == "" then return end
  local workspace = vim.fn.stdpath("data") .. "/jdtls-workspaces/" .. vim.fn.sha256(root)
  require("jdtls").start_or_attach({
    cmd = { "jdtls", "-data", workspace },
    cmd_env = { JAVA_HOME = server_jdk, PATH = server_jdk .. "/bin:" .. vim.env.PATH },
    root_dir = root,
    capabilities = require("blink.cmp").get_lsp_capabilities(),
    settings = { java = { configuration = { runtimes = runtimes } } },
    init_options = { bundles = bundles() },
  }, { dap = { hotcodereplace = "auto" } })
end

return M
