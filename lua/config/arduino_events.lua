local M = {}

function M.setup()
  vim.api.nvim_create_autocmd("FileType", {
    group = vim.api.nvim_create_augroup("ArduinoSketchCommands", { clear = true }),
    pattern = "arduino",
    callback = function(ev)
      local lsp = require("config.arduino_lsp")
      if lsp.configure_source_file(ev.buf) then return end
      if vim.api.nvim_buf_get_name(ev.buf):match("%.ino$") then
        require("config.arduino_library").sync_cli_args(vim.api.nvim_buf_get_name(ev.buf))
        lsp.set_sketch(ev.buf)
        if require("config.platform").os() == "windows" then
          require("config.arduino_windows").register_commands(ev.buf)
        else
          vim.cmd("runtime plugin/arduino.vim")
        end
      end
    end,
  })
  vim.api.nvim_create_autocmd("FileType", {
    group = vim.api.nvim_create_augroup("ArduinoCompanionSource", { clear = true }),
    pattern = { "c", "cpp" },
    callback = function(ev)
      local lsp = require("config.arduino_lsp")
      local filename = vim.api.nvim_buf_get_name(ev.buf)
      if lsp.is_arduino_source(filename) then lsp.configure_source_file(ev.buf) end
    end,
  })
  vim.api.nvim_create_autocmd("BufEnter", {
    group = vim.api.nvim_create_augroup("ArduinoLibraryClangd", { clear = true }),
    pattern = { "*.h", "*.hpp", "*.c", "*.cpp" },
    callback = function(ev)
      local lsp = require("config.arduino_lsp")
      local filename = vim.api.nvim_buf_get_name(ev.buf)
      if lsp.is_arduino_source(filename) then lsp.configure_source_file(ev.buf) end
    end,
  })
  vim.api.nvim_create_autocmd("BufEnter", {
    group = vim.api.nvim_create_augroup("ArduinoSketchLibrary", { clear = true }),
    pattern = "*.ino",
    callback = function(ev)
      require("config.arduino_library").sync_cli_args(vim.api.nvim_buf_get_name(ev.buf))
    end,
  })
  vim.api.nvim_create_autocmd({ "CursorMoved", "CursorHold" }, {
    group = vim.api.nvim_create_augroup("ArduinoBoardLspSync", { clear = true }),
    pattern = "*.ino",
    callback = function() require("config.arduino_lsp").sync_board() end,
  })
end

return M
