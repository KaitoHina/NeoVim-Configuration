local M = {}
local platform = require("config.platform")

local configured_board
local active_sketch

local function stop_library_clangd()
  for _, client in ipairs(vim.lsp.get_clients({ name = "arduino_library_clangd" })) do
    client:stop(true)
  end
end

local function set_sketch_path(sketch)
  if sketch == active_sketch then return end
  active_sketch = sketch
  stop_library_clangd()
end

function M.set_sketch(bufnr)
  set_sketch_path(vim.api.nvim_buf_get_name(bufnr))
end

local function companion_sketch(filename)
  local folder = vim.fs.dirname(filename)
  local sketch = vim.fs.joinpath(folder, vim.fs.basename(folder) .. ".ino")
  if vim.fn.filereadable(sketch) == 1 then return sketch end
end

function M.is_arduino_source(filename)
  if companion_sketch(filename) then return true end
  if M.library_root(filename) then return true end
  return active_sketch ~= nil and vim.fs.dirname(filename) == vim.fs.dirname(active_sketch)
end

function M.library_root(filename)
  local library_file = vim.fs.find("library.properties", {
    path = vim.fs.dirname(filename), upward = true,
  })[1]
  if not library_file then return nil end
  local root = vim.fs.dirname(library_file)
  local config = platform.arduino_config()
  local user_dir = config and config.directories and config.directories.user
    or vim.fn.expand("~/Documents/Arduino")
  local installed_libraries = vim.fs.joinpath(user_dir, "libraries") .. "/"
  if root:sub(1, #installed_libraries) == installed_libraries then return root end
  if active_sketch and active_sketch:sub(1, #root + 1) == root .. "/" then return root end
end

local function source_root(filename)
  if companion_sketch(filename) then return vim.fs.dirname(filename) end
  local library_root = M.library_root(filename)
  if library_root then return library_root end
  if active_sketch and vim.fs.dirname(filename) == vim.fs.dirname(active_sketch) then
    return vim.fs.dirname(active_sketch)
  end
end

function M.attach_library_clangd(bufnr)
  if not vim.api.nvim_buf_is_valid(bufnr) or not vim.b[bufnr].arduino_clangd_managed then return end
  if #vim.lsp.get_clients({ name = "arduino_library_clangd", bufnr = bufnr }) > 0 then return end
  local root = source_root(vim.api.nvim_buf_get_name(bufnr))
  if not root then return end
  local cmd = { platform.mason_executable("clangd"), "--background-index", "--clang-tidy" }
  if active_sketch and vim.fn.filereadable(active_sketch) == 1 then
    local board = vim.g.arduino_board or "arduino:avr:uno"
    local build = vim.fn.stdpath("cache") .. "/arduino-clangd/" .. vim.fn.sha256(active_sketch .. board):sub(1, 16)
    vim.fn.mkdir(build, "p")
    local cli = platform.arduino_cli()
    local args = { cli or "arduino-cli", "compile", "--fqbn", board, "--only-compilation-database",
      "--build-path", build }
    require("config.arduino_library").add_compile_args(args, active_sketch)
    table.insert(args, vim.fs.dirname(active_sketch))
    local output = cli and vim.fn.system(args) or "找不到 arduino-cli"
    if not cli or vim.v.shell_error ~= 0 then
      vim.notify("Arduino 編譯資料庫建立失敗：" .. output, vim.log.levels.ERROR)
    else
      table.insert(cmd, "--compile-commands-dir=" .. build)
      local config = platform.arduino_config()
      local data_dir = config and config.directories and config.directories.data
      if data_dir then table.insert(cmd, "--query-driver=" .. vim.fs.joinpath(data_dir, "packages") .. "/**") end
    end
  end
  vim.lsp.start({
    name = "arduino_library_clangd",
    cmd = cmd,
    root_dir = root,
    capabilities = require("cmp_nvim_lsp").default_capabilities(),
  }, { bufnr = bufnr })
end

function M.configure_source_file(bufnr)
  local filename = vim.api.nvim_buf_get_name(bufnr)
  local extension = filename:match("%.([^.]+)$")
  if extension ~= "h" and extension ~= "hpp" and extension ~= "c" and extension ~= "cpp" then
    return false
  end
  local sketch = companion_sketch(filename)
  if sketch then set_sketch_path(sketch) end
  vim.b[bufnr].arduino_clangd_managed = source_root(filename) ~= nil
  local filetype = extension == "c" and "c" or "cpp"
  if vim.bo[bufnr].filetype ~= filetype then vim.bo[bufnr].filetype = filetype end
  if vim.b[bufnr].arduino_clangd_managed then M.attach_library_clangd(bufnr) end
  return true
end

function M.command()
  local board = vim.g.arduino_board or "arduino:avr:uno"
  configured_board = board
  local cmd = {
    platform.mason_executable("arduino-language-server"),
    "-cli", platform.arduino_cli() or "arduino-cli",
    "-clangd", platform.mason_executable("clangd"),
    "-fqbn", board,
  }
  local config_file = platform.arduino_config_file()
  if config_file then vim.list_extend(cmd, { "-cli-config", config_file }) end
  return cmd
end

function M.sync_board()
  local board = vim.g.arduino_board
  if not board or not configured_board or board == configured_board then return end
  vim.schedule(function()
    if board == configured_board then return end
    stop_library_clangd()
    vim.lsp.enable("arduino_language_server", false)
    vim.wait(900, function()
      return #vim.lsp.get_clients({ name = "arduino_language_server" }) == 0
    end, 50)
    vim.lsp.config("arduino_language_server", { cmd = M.command() })
    vim.lsp.enable("arduino_language_server", true)
    for _, bufnr in ipairs(vim.api.nvim_list_bufs()) do
      if vim.api.nvim_buf_is_loaded(bufnr) and vim.bo[bufnr].filetype == "arduino" then
        vim.api.nvim_buf_call(bufnr, function()
          vim.cmd("doautocmd FileType arduino")
        end)
      end
    end
  end)
end

return M
