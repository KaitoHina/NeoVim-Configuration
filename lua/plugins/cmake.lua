-- 重啟 clangd（只影響本 nvim），讓它重讀最新的 compile_commands.json
-- 不能用 :lsp restart，那是當前 buffer 範圍的命令；Cg 回呼時當前是 quickfix，會靜默失敗
local function restart_clangd()
  vim.schedule(function()
    local bufs = {}
    for _, c in ipairs(vim.lsp.get_clients({ name = "clangd" })) do
      for b in pairs(c.attached_buffers or {}) do bufs[b] = true end
    end
    vim.lsp.enable("clangd", false)
    vim.wait(900, function()
      return #vim.lsp.get_clients({ name = "clangd" }) == 0
    end, 50)
    vim.lsp.enable("clangd", true)
    -- 只有 FileType 事件才會重新 attach，所以要對原本的 buffer 重送一次
    for b in pairs(bufs) do
      if vim.api.nvim_buf_is_valid(b) then
        vim.api.nvim_buf_call(b, function()
          vim.cmd("doautocmd FileType " .. vim.bo[b].filetype)
        end)
      end
    end
  end)
end

local function generated(result)
  if not result:is_ok() then
    vim.schedule(function()
      vim.notify(result.message and result.message ~= "" and result.message or "CMake Generate failed", vim.log.levels.ERROR)
    end)
    return
  end
  vim.schedule(function()
    local ok, tree = pcall(require, "nvim-tree.api")
    if ok and tree.tree.is_visible() then tree.tree.reload() end
    restart_clangd()
  end)
end

-- C/C++ CMake 專案整合
return {
  "Civitasv/cmake-tools.nvim",
  ft = { "c", "cpp", "cmake" },
  cmd = {
    "CMakeGenerate", "CMakeBuild", "CMakeClean",
    "CMakeRunCurrentFile", "CMakeQuickRun", "CMakeDebugCurrentFile",
  },
  keys = {
    { "<leader>Cg", function()
        -- CMake 產生建置系統後自動重啟 LSP，讓 clangd 讀取最新的 compile_commands.json
        require("cmake-tools").generate({}, generated)
      end, desc = "CMake Generate & Refresh LSP" },
    { "<leader>Cb", "<cmd>CMakeBuild<CR>", desc = "CMake Build" },
    { "<leader>CB", "<cmd>CMakeBuild!<CR>", desc = "CMake Clean Build" },
    { "<leader>Cc", "<cmd>CMakeClean<CR>", desc = "CMake Clean Build Artifacts" },
    { "<leader>Ct", function()
        local cmake = require("cmake-tools")
        cmake.select_build_type(function(selected)
          if selected:is_ok() then
            cmake.generate({}, generated)
          elseif selected.message and not selected.message:find("cancelled", 1, true) then
            vim.schedule(function() vim.notify(selected.message, vim.log.levels.ERROR) end)
          end
        end)
      end, desc = "CMake Select Build Type & Generate" },
    { "<leader>Cr", "<cmd>CMakeRunCurrentFile<CR>", desc = "CMake Run Current File" },
    { "<leader>Cq", "<cmd>CMakeQuickRun<CR>", desc = "CMake Quick Run" },
    { "<leader>Cd", "<cmd>CMakeDebugCurrentFile<CR>", desc = "CMake Debug Current File" },
  },
  dependencies = {
    "nvim-lua/plenary.nvim",
    "nvim-telescope/telescope.nvim",
    "mfussenegger/nvim-dap",
  },
  config = function()
    -- Visual Studio generators do not produce compile_commands.json; Ninja does.
    if require("config.platform").os() == "windows" and not vim.env.CMAKE_GENERATOR
      and vim.fn.executable("ninja") == 1 then
      vim.env.CMAKE_GENERATOR = "Ninja"
    end
    local build_directory = "build/${variant:buildType}"

    require("cmake-tools").setup({
      cmake_build_directory = build_directory,

      -- 各 variant 的 compile_commands.json 由 CMake 寫在對應建置目錄。
      -- 不在專案根目錄產生可能過期的副本；clangd 需另行指定目前 variant 的路徑。
      cmake_compile_commands_options = { action = "none" },

      -- 預設在產生建置系統時輸出 compile_commands.json，方便 clangd / LSP 使用
      cmake_generate_options = { "-DCMAKE_EXPORT_COMPILE_COMMANDS=1" },
      cmake_build_options = {},
      cmake_executor = {
        -- configure / build 這類命令用 quickfix 顯示輸出，方便檢查錯誤
        name = "quickfix",
        opts = {
          show = "always",
          position = "belowright",
          size = 10,
          encoding = "utf-8",
          auto_close_when_success = true,
        },
      },
      cmake_runner = {
        -- 執行目標程式時使用終端機，適合互動式輸入與觀察輸出
        name = "terminal",
        opts = {
          name = "Runner Terminal",
          prefix_name = "[CMakeTools]: ",
          split_direction = "horizontal",
          split_size = 11,
          single_terminal_per_instance = true,
          single_terminal_per_tab = true,
          keep_terminal_static_location = true,
          auto_resize = true,
          start_insert = false,
          focus = false,
          do_not_add_newline = false,
          use_shell_alias = false,
        },
      },
    })

    -- cmake-tools 還原 session 時，可能保留未展開的建置目錄。
    -- 在首次 Generate / Build / Clean 之前，以已還原的 variant 更新路徑。
    local cmake = require("cmake-tools")
    local function restore_variant_build_dir()
      local config = cmake.get_config()
      local template = config:no_expand_build_directory_path()
      if config.variant and template:find("${variant:buildType}", 1, true)
        and not (cmake.has_cmake_preset() and config.configure_preset) then
        config:update_build_dir(config:prepare_build_directory(), template)
      end
    end
    restore_variant_build_dir()
    vim.api.nvim_create_autocmd("User", {
      pattern = "CMakeToolsEnterProject",
      callback = restore_variant_build_dir,
    })
  end,
}
