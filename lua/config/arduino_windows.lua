-- Portable Arduino CLI commands for Windows, where vim-arduino exits early.
local M = {}

local function cli()
  local path = require("config.platform").arduino_cli()
  if not path then vim.notify("請先安裝 arduino-cli 並加入 PATH", vim.log.levels.ERROR) end
  return path
end

local function sketch(bufnr)
  return vim.fs.dirname(vim.api.nvim_buf_get_name(bufnr))
end

local function build_path(bufnr)
  local board = vim.g.arduino_board or "arduino:avr:uno"
  local path = vim.fs.joinpath(vim.fn.stdpath("cache"), "arduino-build",
    vim.fn.sha256(sketch(bufnr) .. board):sub(1, 16))
  vim.fn.mkdir(path, "p")
  return path
end

local function run(args, bufnr, on_success)
  local executable = cli()
  if not executable then return end
  local cmd = vim.list_extend({ executable }, args)
  vim.system(cmd, { text = true, cwd = sketch(bufnr) }, function(result)
    vim.schedule(function()
      local output = ((result.stdout or "") .. (result.stderr or "")):gsub("%s+$", "")
      vim.notify(output ~= "" and output or table.concat(args, " "),
        result.code == 0 and vim.log.levels.INFO or vim.log.levels.ERROR)
      if result.code == 0 and on_success then on_success() end
    end)
  end)
end

local function json(args)
  local executable = cli()
  if not executable then return nil end
  local result = vim.system(vim.list_extend({ executable }, args), { text = true }):wait()
  if result.code ~= 0 then
    vim.notify(result.stderr or "Arduino CLI 失敗", vim.log.levels.ERROR)
    return nil
  end
  local ok, data = pcall(vim.json.decode, result.stdout)
  if ok then return data end
  vim.notify("Arduino CLI 回傳無效 JSON", vim.log.levels.ERROR)
end

local function choose_port(callback)
  local data = json({ "board", "list", "--format", "json" })
  if not data then return end
  local ports = {}
  for _, item in ipairs(data.detected_ports or {}) do
    if item.port and item.port.address then table.insert(ports, item.port.address) end
  end
  if #ports == 0 then
    vim.notify("找不到 Arduino 連接埠", vim.log.levels.WARN)
    return
  end
  vim.ui.select(ports, { prompt = "Arduino port" }, callback)
end

local function attach(bufnr)
  local port = vim.g.arduino_serial_port
  local args = { "board", "attach", "-b", vim.g.arduino_board or "arduino:avr:uno" }
  if port then vim.list_extend(args, { "-p", port }) end
  if vim.g.arduino_programmer then vim.list_extend(args, { "-P", vim.g.arduino_programmer }) end
  table.insert(args, sketch(bufnr))
  run(args, bufnr)
end

local function run_serial(bufnr)
  local port = vim.g.arduino_serial_port
  if not port then
    choose_port(function(selected)
      if selected then vim.g.arduino_serial_port = selected; run_serial(bufnr) end
    end)
    return
  end
  local executable = cli()
  if not executable then return end
  vim.cmd("botright split")
  vim.fn.termopen({ executable, "monitor", "-p", port, "-b", vim.g.arduino_board or "arduino:avr:uno",
    "-c", "baudrate=" .. (vim.g.arduino_serial_baud or 9600) },
    { cwd = sketch(bufnr) })
  vim.cmd("startinsert")
end

function M.register_commands(bufnr)
  local function command(name, callback, nargs)
    vim.api.nvim_buf_create_user_command(bufnr, name, callback, { nargs = nargs or 0, force = true })
  end
  command("ArduinoChooseBoard", function(opts)
    if opts.args ~= "" then vim.g.arduino_board = opts.args; attach(bufnr); return end
    local data = json({ "board", "listall", "--format", "json" })
    if not data then return end
    local boards = {}
    for _, board in ipairs(data.boards or {}) do
      if board.fqbn and board.platform and board.platform.release
        and board.platform.release.installed then table.insert(boards, board) end
    end
    vim.ui.select(boards, { prompt = "Arduino board", format_item = function(item)
      return item.name .. " (" .. item.fqbn .. ")"
    end }, function(item)
      if item then vim.g.arduino_board = item.fqbn; attach(bufnr) end
    end)
  end, "?")
  command("ArduinoChoosePort", function(opts)
    if opts.args ~= "" then vim.g.arduino_serial_port = opts.args; attach(bufnr); return end
    choose_port(function(port)
      if port then vim.g.arduino_serial_port = port; attach(bufnr) end
    end)
  end, "?")
  command("ArduinoChooseProgrammer", function(opts)
    if opts.args ~= "" then vim.g.arduino_programmer = opts.args; attach(bufnr); return end
    local data = json({ "board", "details", "-b", vim.g.arduino_board or "arduino:avr:uno",
      "--list-programmers", "--format", "json" })
    if not data then return end
    vim.ui.select(data.programmers or {}, { prompt = "Arduino programmer", format_item = function(item)
      return item.name .. " (" .. item.id .. ")"
    end }, function(item)
      if item then vim.g.arduino_programmer = item.id; attach(bufnr) end
    end)
  end, "?")
  command("ArduinoAttach", function(opts)
    if opts.args ~= "" then vim.g.arduino_serial_port = opts.args end
    attach(bufnr)
  end, "?")
  command("ArduinoVerify", function()
    if vim.bo[bufnr].modified then vim.api.nvim_buf_call(bufnr, function() vim.cmd.write() end) end
    local args = require("config.arduino_library").add_compile_args(
      { "compile", "-b", vim.g.arduino_board or "arduino:avr:uno", "--build-path", build_path(bufnr) },
      vim.api.nvim_buf_get_name(bufnr))
    table.insert(args, sketch(bufnr))
    run(args, bufnr)
  end)
  local function upload(on_success)
    local port = vim.g.arduino_serial_port
    if not port then vim.notify("請先使用 :ArduinoChoosePort", vim.log.levels.WARN); return end
    if vim.bo[bufnr].modified then vim.api.nvim_buf_call(bufnr, function() vim.cmd.write() end) end
    local args = { "compile", "-u", "-b", vim.g.arduino_board or "arduino:avr:uno",
      "-p", port, "--build-path", build_path(bufnr) }
    if vim.g.arduino_programmer then vim.list_extend(args, { "-P", vim.g.arduino_programmer }) end
    require("config.arduino_library").add_compile_args(args, vim.api.nvim_buf_get_name(bufnr))
    table.insert(args, sketch(bufnr))
    run(args, bufnr, on_success)
  end
  command("ArduinoUpload", function() upload() end)
  command("ArduinoSerial", function() run_serial(bufnr) end)
  command("ArduinoUploadAndSerial", function() upload(function() run_serial(bufnr) end) end)
  command("ArduinoSetBaud", function(opts) vim.g.arduino_serial_baud = tonumber(opts.args) end, 1)
  command("ArduinoGetInfo", function() run({ "board", "attach", sketch(bufnr) }, bufnr) end)
  command("ArduinoInfo", function() run({ "board", "attach", sketch(bufnr) }, bufnr) end)
end

function M.setup()
  vim.g.arduino_board = vim.g.arduino_board or "arduino:avr:uno"
end

return M
