local M = {}

function M.setup()
  local ns = vim.api.nvim_create_namespace("ArduinoSyntaxColors")
  local previous = {}

  local function set_variable_color()
    local parameter = vim.api.nvim_get_hl(0, { name = "@variable.parameter", link = false })
    vim.api.nvim_set_hl(ns, "@variable.cpp", { fg = parameter.fg or 0xB8B4D0 })
  end
  set_variable_color()

  local function update_window(win)
    if not vim.api.nvim_win_is_valid(win) then return end
    local filetype = vim.bo[vim.api.nvim_win_get_buf(win)].filetype
    if filetype == "arduino" then
      if previous[win] == nil then
        previous[win] = vim.api.nvim_get_hl_ns({ winid = win })
      end
      vim.api.nvim_win_set_hl_ns(win, ns)
    elseif previous[win] ~= nil then
      if vim.api.nvim_get_hl_ns({ winid = win }) == ns then
        vim.api.nvim_win_set_hl_ns(win, previous[win])
      end
      previous[win] = nil
    end
  end

  local group = vim.api.nvim_create_augroup("ArduinoSyntaxColors", { clear = true })
  vim.api.nvim_create_autocmd({ "BufEnter", "WinEnter" }, {
    group = group,
    callback = function() update_window(vim.api.nvim_get_current_win()) end,
  })
  vim.api.nvim_create_autocmd("FileType", {
    group = group,
    pattern = "arduino",
    callback = function(ev)
      for _, win in ipairs(vim.fn.win_findbuf(ev.buf)) do update_window(win) end
    end,
  })
  vim.api.nvim_create_autocmd("WinClosed", {
    group = group,
    callback = function(ev) previous[tonumber(ev.match)] = nil end,
  })
  vim.api.nvim_create_autocmd("ColorScheme", {
    group = group,
    callback = set_variable_color,
  })
  update_window(vim.api.nvim_get_current_win())
end

return M
