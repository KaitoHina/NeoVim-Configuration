local M = {}

function M.os()
  local name = vim.uv.os_uname().sysname
  if name == "Windows_NT" or vim.fn.has("win32") == 1 then return "windows" end
  if name == "Darwin" then return "mac" end
  return "linux"
end

function M.arch()
  return vim.uv.os_uname().machine
end

function M.jdtls_config_name()
  local os = M.os()
  if os == "windows" then return "win" end
  if os == "mac" then return M.arch() == "arm64" and "mac_arm" or "mac" end
  return (M.arch() == "aarch64" or M.arch() == "arm64") and "linux_arm" or "linux"
end

function M.executable(name)
  local path = vim.fn.exepath(name)
  return path ~= "" and path or nil
end

function M.mason_executable(name)
  local path = vim.fn.stdpath("data") .. "/mason/bin/" .. name
  local candidates = M.os() == "windows" and { path .. ".exe", path .. ".cmd", path .. ".bat", path }
    or { path }
  for _, candidate in ipairs(candidates) do
    if vim.fn.executable(candidate) == 1 then return candidate end
  end
  return M.executable(name) or name
end

function M.jdtls_java()
  local homes = { vim.env.JDTLS_JAVA_HOME }
  if M.os() == "mac" then
    vim.list_extend(homes, { "/opt/homebrew/opt/openjdk@21", "/usr/local/opt/openjdk@21" })
  end
  for _, home in ipairs(homes) do
    if home and home ~= "" then
      local path = home .. (M.os() == "windows" and "/bin/java.exe" or "/bin/java")
      if vim.fn.executable(path) == 1 then return path end
    end
  end
  local java_home = vim.env.JAVA_HOME
  if java_home and java_home ~= "" then
    local path = java_home .. (M.os() == "windows" and "/bin/java.exe" or "/bin/java")
    if vim.fn.executable(path) == 1 then return path end
  end
  return M.executable("java")
end

function M.java_home(java_cmd)
  local output = vim.fn.system({ java_cmd, "-XshowSettings:properties", "-version" })
  local home = output:match("java%.home%s*=%s*([^\r\n]+)")
  if vim.v.shell_error == 0 and home and vim.fn.isdirectory(home) == 1 then return home end
  local resolved = vim.uv.fs_realpath(java_cmd) or java_cmd
  return vim.fn.fnamemodify(resolved, ":h:h")
end

function M.arduino_cli()
  local cli = M.executable("arduino-cli")
  if cli then return cli end
  if M.os() == "mac" then
    for _, path in ipairs({ "/opt/homebrew/bin/arduino-cli", "/usr/local/bin/arduino-cli" }) do
      if vim.fn.executable(path) == 1 then return path end
    end
  end
  return nil
end

function M.ensure_arduino_cli_on_path()
  local cli = M.arduino_cli()
  if cli and not M.executable("arduino-cli") then
    vim.env.PATH = vim.fs.dirname(cli) .. ":" .. vim.env.PATH
  end
  return cli
end

local arduino_config
function M.arduino_config()
  if arduino_config then return arduino_config end
  local cli = M.arduino_cli()
  if not cli then return nil end
  local output = vim.fn.system({ cli, "config", "dump", "--format", "json" })
  if vim.v.shell_error ~= 0 then return nil end
  local ok, decoded = pcall(vim.json.decode, output)
  arduino_config = ok and decoded.config or nil
  return arduino_config
end

function M.arduino_config_file()
  local custom = vim.env.ARDUINO_CONFIG_FILE
  if custom and custom ~= "" then return custom end
  local config = M.arduino_config()
  local data_dir = config and config.directories and config.directories.data
  if not data_dir then return nil end
  local path = vim.fs.joinpath(data_dir, "arduino-cli.yaml")
  if vim.fn.filereadable(path) == 0 then
    local cli = M.arduino_cli()
    if cli then vim.fn.system({ cli, "config", "init", "--dest-file", path }) end
  end
  return vim.fn.filereadable(path) == 1 and path or nil
end

return M
