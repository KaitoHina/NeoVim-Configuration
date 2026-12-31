local function get_jdtls()
  -- Get the Mason Registry to gain access to downloaded binaries
  local mason_registry = require("mason-registry")
  -- Find the JDTLS package in the Mason Regsitry
  local jdtls = mason_registry.get_package('jdtls')
  -- Find the full path to the directory where Mason has downloaded the JDTLS binaries
  local jdtls_path = jdtls:get_install_path()
  -- Obtain the path to the jar which runs the language server
  local launcher = vim.fn.glob(jdtls_path .. "/plugins/org.eclipse.equinox.launcher_*.jar")
  local SYSTEM = require("config.platform").jdtls_config_name()
  -- Obtain the path to configuration files for your specific operating system
  local config = jdtls_path .. "/config_" .. SYSTEM
  -- Obtain the path to the Lomboc jar
  local lombok = jdtls_path .. "/lombok.jar"
  return launcher, config, lombok
end

local function get_bundles()
  -- Get the Mason Registry to gain access to downloaded binaries
  local mason_registry = require("mason-registry")
  -- Find the Java Debug Adapter package in the Mason Registry
  local java_debug = mason_registry.get_package("java-debug-adapter")
  -- Obtain the full path to the directory where Mason has downloaded the Java Debug Adapter binaries
  local java_debug_path = java_debug:get_install_path()

  local bundles = {
    vim.fn.glob(java_debug_path .. "/extension/server/com.microsoft.java.debug.plugin-*.jar", true),
  }

  -- Find the Java Test package in the Mason Registry
  local java_test = mason_registry.get_package("java-test")
  -- Obtain the full path to the directory where Mason has downloaded the Java Test binaries
  local java_test_path = java_test:get_install_path()
  -- These two jars are runtime dependencies, not OSGi bundles.
  local excluded = {
    ["com.microsoft.java.test.runner-jar-with-dependencies.jar"] = true,
    ["jacocoagent.jar"] = true,
  }
  for _, jar in ipairs(vim.split(vim.fn.glob(java_test_path .. "/extension/server/*.jar", true), "\n")) do
    if jar ~= "" and not excluded[vim.fn.fnamemodify(jar, ":t")] then
      table.insert(bundles, jar)
    end
  end

  return bundles
end

local function get_workspace(root_dir)
  local workspace_path = vim.fn.stdpath("cache") .. "/jdtls/1.55/workspace/"

  -- Ensure the base directory exists
  vim.fn.mkdir(workspace_path, "p")

  -- Determine the project name
  local project_path = root_dir or vim.fn.getcwd()
  local project_name = vim.fn.fnamemodify(project_path, ":t")
    .. "-" .. vim.fn.sha256(project_path):sub(1, 8)
  -- Create the workspace directory by concatenating the designated workspace path and the project name
  local workspace_dir = workspace_path .. project_name
  return workspace_dir
end

local function java_keymaps(bufnr)
  -- Allow yourself to run JdtCompile as a Vim command
  vim.cmd(
    "command! -buffer -nargs=? -complete=custom,v:lua.require'jdtls'._complete_compile JdtCompile lua require('jdtls').compile(<f-args>)")
  -- Allow yourself/register to run JdtUpdateConfig as a Vim command
  vim.cmd("command! -buffer JdtUpdateConfig lua require('jdtls').update_project_config()")
  -- Allow yourself/register to run JdtBytecode as a Vim command
  vim.cmd("command! -buffer JdtBytecode lua require('jdtls').javap()")
  -- Allow yourself/register to run JdtShell as a Vim command
  vim.cmd("command! -buffer JdtJshell lua require('jdtls').jshell()")

  -- Set a Vim motion to <Space> + <Shift>J + o to organize imports in normal mode
  vim.keymap.set("n", "<leader>Jo", "<Cmd>lua require('jdtls').organize_imports()<CR>",
    { buffer = bufnr, desc = "[J]ava [O]rganize Imports" })
  -- Set a Vim motion to <Space> + <Shift>J + v to extract the code under the cursor to a variable
  vim.keymap.set("n", "<leader>Jv", "<Cmd>lua require('jdtls').extract_variable()<CR>",
    { buffer = bufnr, desc = "[J]ava Extract [V]ariable" })
  -- Set a Vim motion to <Space> + <Shift>J + v to extract the code selected in visual mode to a variable
  vim.keymap.set("v", "<leader>Jv", "<Esc><Cmd>lua require('jdtls').extract_variable(true)<CR>",
    { buffer = bufnr, desc = "[J]ava Extract [V]ariable" })
  -- Set a Vim motion to <Space> + <Shift>J + <Shift>C to extract the code under the cursor to a static variable
  vim.keymap.set("n", "<leader>JC", "<Cmd>lua require('jdtls').extract_constant()<CR>",
    { buffer = bufnr, desc = "[J]ava Extract [C]onstant" })
  -- Set a Vim motion to <Space> + <Shift>J + <Shift>C to extract the code selected in visual mode to a static variable
  vim.keymap.set("v", "<leader>JC", "<Esc><Cmd>lua require('jdtls').extract_constant(true)<CR>",
    { buffer = bufnr, desc = "[J]ava Extract [C]onstant" })
  -- Set a Vim motion to <Space> + <Shift>J + t to run the test method currently under the cursor
  vim.keymap.set("n", "<leader>Jt", "<Cmd>lua require('jdtls.dap').test_nearest_method()<CR>",
    { buffer = bufnr, desc = "[J]ava [T]est Method" })
  -- Set a Vim motion to <Space> + <Shift>J + t to run the test method that is currently selected in visual mode
  vim.keymap.set("v", "<leader>Jt", "<Esc><Cmd>lua require('jdtls.dap').test_nearest_method()<CR>",
    { buffer = bufnr, desc = "[J]ava [T]est Method" })
  -- Set a Vim motion to <Space> + <Shift>J + <Shift>T to run an entire test suite (class)
  vim.keymap.set("n", "<leader>JT", "<Cmd>lua require('jdtls.dap').test_class()<CR>", { buffer = bufnr, desc = "[J]ava [T]est Class" })
  -- Set a Vim motion to <Space> + <Shift>J + u to update the project configuration
  vim.keymap.set("n", "<leader>Ju", "<Cmd>JdtUpdateConfig<CR>", { buffer = bufnr, desc = "[J]ava [U]pdate Config" })

  -- Set a Vim motion to <Space> + <Shift>J + h to override the default hover keybinding
  vim.keymap.set("n", "<leader>ch", function()
    vim.lsp.buf.hover({
      border = "rounded",
      max_width = 60,
      max_height = 15,
    })
  end, { buffer = bufnr, desc = "[C]ode [H]over Documentation" })

  -- Set a Vim motion to <Space> + <Shift>J + K to override the default pretty hover keybinding
  vim.keymap.set("n", "<leader>K", function()
    vim.lsp.buf.hover({
      border = "rounded",
      max_width = 60,
      max_height = 15,
    })
  end, { buffer = bufnr, desc = "Hover (pretty)" })
end

local function setup_jdtls()
  -- Get access to the jdtls plugin and all of its functionality
  local jdtls = require('jdtls')

  -- Get the paths to the jdtls jar, operating specific configuration directory, and lombok jar
  local launcher, os_config, lombok = get_jdtls()

  if launcher == "" then
    vim.notify("JDTLS 尚未安裝完成；請稍後重新開啟 Java 檔案", vim.log.levels.WARN)
    return
  end

  -- Get the bundles list with the jars to the debug adapter, and testing adapters
  local bundles = get_bundles()

  -- Determine the root directory of the project by looking for these specific markers
  local root_dir = jdtls.setup.find_root({ ".git", "mvnw", "gradlew", "pom.xml", "build.gradle" })

  -- Keep JDTLS project data inside the configured cache directory.
  local workspace_dir = get_workspace(root_dir)

  -- Tell our JDTLS language features it is capable of
  local capabilities = {
    workspace = {
      configuration = true,
    },
    textDocument = {
      completion = {
        snippetSupport = false,
      },
    },
  }

  local lsp_capabilities = require("cmp_nvim_lsp").default_capabilities()

  -- Extend the capabilities with the lsp_capabilities
  capabilities = vim.tbl_extend("force", capabilities, lsp_capabilities)
  -- JDTLS can register a broad watch on the project parent; on macOS this
  -- exhausts fs_event handles in large workspaces and interrupts saves.
  capabilities.workspace.didChangeWatchedFiles = { dynamicRegistration = false }

  -- Get the default extended client capablities of the JDTLS language server
  local extendedClientCapabilities = jdtls.extendedClientCapabilities
  -- Modify one property called resolveAdditionalTextEditsSupport and set it to true
  extendedClientCapabilities.resolveAdditionalTextEditsSupport = true

  -- Set the command that starts the JDTLS language server jar
  local java_cmd = require("config.platform").jdtls_java()
  if not java_cmd then
    vim.notify("JDTLS 1.55 需要 Java 21 或更新版本；找不到 java", vim.log.levels.ERROR)
    return
  end
  local java_version = vim.fn.system({ java_cmd, "-version" })
  local major = tonumber(java_version:match('version "(%d+)')) or 0
  if major < 21 or major > 24 then
    vim.notify("JDTLS 1.55 請使用 Java 21–24；目前偵測到 " .. java_version
      .. "。可設定 JDTLS_JAVA_HOME 指向 JDK 21", vim.log.levels.ERROR)
    return
  end
  local cmd = {
    java_cmd,
    "-Declipse.application=org.eclipse.jdt.ls.core.id1",
    "-Dosgi.bundles.defaultStartLevel=4",
    "-Declipse.product=org.eclipse.jdt.ls.core.product",
    "-Dlog.protocol=true",
    "-Dlog.level=ALL",
    "-Xmx1g",
    "--add-modules=ALL-SYSTEM",
    "--add-opens",
    "java.base/java.util=ALL-UNNAMED",
    "--add-opens",
    "java.base/java.lang=ALL-UNNAMED",
    "-javaagent:" .. lombok,
    "-jar",
    launcher,
    "-configuration",
    os_config,
    "-data",
    workspace_dir,
  }

  -- Configure settings in the JDTLS server
  local settings = {
    java = {
      -- 格式化交給 conform.nvim + google-java-format
      -- （原本的 intellij-java-google-style.xml 是 IntelliJ 格式，JDT-LS 讀不懂）
      format = {
        enabled = false,
      },
      -- Enable downloading archives from eclipse automatically
      eclipse = {
        downloadSource = true,
      },
      -- Enable downloading archives from maven automatically
      maven = {
        downloadSources = true,
      },
      -- Enable method signature help
      signatureHelp = {
        enabled = true,
      },
      -- Use the fernflower decompiler when using the javap command to decompile byte code back to java code
      contentProvider = {
        preferred = "fernflower",
      },
      -- Setup automatical package import oranization on file save
      saveActions = {
        organizeImports = true,
      },
      -- Customize completion options
      completion = {
        -- When using an unimported static method, how should the LSP rank possible places to import the static method from
        favoriteStaticMembers = {
          "org.hamcrest.MatcherAssert.assertThat",
          "org.hamcrest.Matchers.*",
          "org.hamcrest.CoreMatchers.*",
          "org.junit.jupiter.api.Assertions.*",
          "java.util.Objects.requireNonNull",
          "java.util.Objects.requireNonNullElse",
          "org.mockito.Mockito.*",
        },
        -- Try not to suggest imports from these packages in the code action window
        filteredTypes = {
          "com.sun.*",
          "io.micrometer.shaded.*",
          "java.awt.*",
          "jdk.*",
          "sun.*",
        },
        -- Set the order in which the language server should organize imports
        importOrder = {
          "java",
          "jakarta",
          "javax",
          "com",
          "org",
        },
      },
      sources = {
        -- How many classes from a specific package should be imported before automatic imports combine them all into a single import
        organizeImports = {
          starThreshold = 9999,
          staticThreshold = 9999,
        },
      },
      -- How should different pieces of code be generated?
      codeGeneration = {
        -- When generating toString use a json format
        toString = {
          template = "${object.className}{${member.name()}=${member.value}, ${otherMembers}}",
        },
        -- When generating hashCode and equals methods use the java 7 objects method
        hashCodeEquals = {
          useJava7Objects = true,
        },
        -- When generating code use code blocks
        useBlocks = true,
      },
      -- If changes to the project will require the developer to update the projects configuration advise the developer before accepting the change
      configuration = {
        updateBuildConfiguration = "interactive",
        runtimes = {
          { name = "JavaSE-" .. major, path = require("config.platform").java_home(java_cmd), default = true },
        },
      },
      -- enable code lens in the lsp
      referencesCodeLens = {
        enabled = true,
      },
      -- enable inlay hints for parameter names,
      inlayHints = {
        parameterNames = {
          enabled = "all",
        },
      },
    },
  }

  -- Create a table called init_options to pass the bundles with debug and testing jar, along with the extended client capablies to the start or attach function of JDTLS
  local init_options = {
    bundles = bundles,
    extendedClientCapabilities = extendedClientCapabilities,
  }

  -- Function that will be ran once the language server is attached
  local on_attach = function(client, bufnr)
    -- Map the Java specific key mappings once the server is attached
    java_keymaps(bufnr)

    -- Setup the java debug adapter of the JDTLS server
    require("jdtls.dap").setup_dap()

    -- setup_dap discovers main classes when a debug session starts.

    -- Refresh the codelens
    -- Code lens enables features such as code reference counts, implemenation counts, and more.
    vim.lsp.codelens.enable(true, { bufnr = bufnr })

    local function enable_inlay_hints()
      if vim.api.nvim_buf_is_valid(bufnr) then
        vim.lsp.inlay_hint.enable(true, { bufnr = bufnr })
      end
    end
    
    local function toggle_inlay_hints()
      vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({ bufnr = bufnr }), { bufnr = bufnr })
    end

    vim.schedule(enable_inlay_hints)

    -- Set a Vim motion to <Space> + H to toggle inlay hints
    vim.keymap.set("n", "<leader>cH", toggle_inlay_hints, { buffer = bufnr, desc = "Toggle Inlay Hints" })

    -- Set to automatically format when saving
    -- Java 改用 conform.nvim + google-java-format，這裡不再註冊 BufWritePre
  end

  -- Create the configuration table for the start or attach function
  local config = {
    cmd = cmd,
    root_dir = root_dir,
    settings = settings,
    capabilities = capabilities,
    init_options = init_options,
    on_attach = on_attach,
  }

  -- Start the JDTLS server
  require('jdtls').start_or_attach(config)
end

return {
  setup_jdtls = setup_jdtls,
}
