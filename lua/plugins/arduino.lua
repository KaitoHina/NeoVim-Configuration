-- Arduino sketch 的板型、連接埠選單和編譯／上傳命令
return {
  "stevearc/vim-arduino",
  cond = require("config.platform").os() ~= "windows", -- 上游外掛明確不支援 Windows
  lazy = false,
  init = function()
    require("config.platform").ensure_arduino_cli_on_path()
    vim.g.arduino_use_cli = 1
    -- vim-arduino 會把上次選的板型存於這個快取；LSP 要在開檔前取得它。
    local cache_dir = vim.env.XDG_CACHE_HOME or vim.fn.expand("~/.cache")
    local cache_file = cache_dir .. "/arduino_cache.vim"
    if vim.fn.filereadable(cache_file) == 1 then
      for _, line in ipairs(vim.fn.readfile(cache_file)) do
        local board = line:match('^let g:_cache_arduino_board = "(.+)"$')
        if board then vim.g.arduino_board = board end
      end
    end
    vim.g.arduino_board = vim.g.arduino_board or "arduino:avr:uno"
    vim.g.arduino_build_path = "" -- 使用 Arduino CLI 的暫存建置目錄
    vim.g.arduino_cli_args = vim.g.arduino_cli_args or "" -- 預設不輸出完整編譯指令
    vim.g.arduino_serial_port_globs = {
      "/dev/cu.usbmodem*", "/dev/cu.usbserial*", "/dev/cu.wchusbserial*",
      "/dev/tty.usbmodem*", "/dev/tty.usbserial*", "/dev/tty.wchusbserial*",
      "/dev/ttyACM*", "/dev/ttyUSB*",
    }
  end,
  config = function()
    require("config.arduino_events").setup()
  end,
}
