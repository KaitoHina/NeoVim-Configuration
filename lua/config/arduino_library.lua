local M = {}

-- A sketch inside a library checkout should compile against that checkout,
-- even when another copy of the library is installed in the sketchbook.
function M.for_sketch(filename)
  if not filename or filename == "" or not filename:lower():match("%.ino$") then return nil end
  local property = vim.fs.find("library.properties", {
    path = vim.fs.dirname(filename), upward = true,
  })[1]
  if not property then return nil end
  return vim.fs.dirname(property)
end

function M.paths_for_sketch(filename)
  local paths = {}
  local seen = {}
  local function add(path)
    if type(path) == "string" and path ~= "" and not seen[path] then
      seen[path] = true
      table.insert(paths, path)
    end
  end
  add(M.for_sketch(filename))
  local configured = vim.g.arduino_library_paths
  if type(configured) == "string" then configured = { configured } end
  if type(configured) == "table" then
    for _, path in ipairs(configured) do add(path) end
  end
  return paths
end

function M.add_compile_args(args, filename)
  for _, path in ipairs(M.paths_for_sketch(filename)) do
    vim.list_extend(args, { "--library", path })
  end
  return args
end

local last_generated
local last_base
local last_library_arg

local function user_cli_args(current)
  if current == last_generated then return last_base end
  if not last_library_arg or last_library_arg == "" then return current end
  local first, final = current:find(last_library_arg, 1, true)
  if not first then return current end
  local before = current:sub(1, first - 1)
  local after = current:sub(final + 1)
  if (before ~= "" and before:sub(-1) ~= " ")
    or (after ~= "" and after:sub(1, 1) ~= " ") then return current end
  before, after = vim.trim(before), vim.trim(after)
  return before .. (before ~= "" and after ~= "" and " " or "") .. after
end

function M.sync_cli_args(filename)
  if require("config.platform").os() == "windows" then return end
  local current = vim.g.arduino_cli_args or ""
  local base = user_cli_args(current)
  local library_args = {}
  for _, path in ipairs(M.paths_for_sketch(filename)) do
    table.insert(library_args, "--library " .. vim.fn.shellescape(path))
  end
  last_library_arg = table.concat(library_args, " ")
  last_base = base
  last_generated = base .. (last_library_arg ~= "" and (base ~= "" and " " or "") .. last_library_arg or "")
  vim.g.arduino_cli_args = last_generated
end

return M
