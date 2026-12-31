# Neovim Config (lazy.nvim)

一套基於 lazy.nvim 打造的現代化 Neovim 配置，支援 LSP（Java, Python, TS 等等），並**預設啟用 Nerd Font 圖示**。

## 🚀 Installation (安裝)

先備份既有的 Neovim 設定與資料。以下命令以全新設定目錄為例；若目錄已存在，先自行備份，再執行 `git clone`。安裝 Nerd Font 後，也要在終端機設定中選用它。Rust 一鍵執行另需安裝 `rustc`。

### macOS（Homebrew）

設定目錄：`~/.config/nvim`。若尚未安裝 Homebrew，先依 [Homebrew 官方安裝說明](https://brew.sh/) 安裝。先執行下行並等待 Xcode Command Line Tools 安裝完成：

```sh
xcode-select --install
```

接著在 macOS 預設的 zsh 執行：

```sh
brew install neovim git ripgrep fd tree-sitter cmake ninja arduino-cli openjdk@21 node python trash
brew install --cask font-hack-nerd-font
printf 'export PATH="%s/bin:$PATH"\n' "$(brew --prefix openjdk@21)" >> ~/.zshrc
export PATH="$(brew --prefix openjdk@21)/bin:$PATH"
arduino-cli core update-index
arduino-cli core install arduino:avr
git clone https://github.com/KaitoHina/NeoVim-Configuration.git ~/.config/nvim
nvim
```

### Linux（Ubuntu 24.04 x86_64 範例）

設定目錄：`~/.config/nvim`。此範例使用 Neovim 官方 x86_64 發行檔，因為 Ubuntu 24.04 的 `apt` 版可能低於所需的 0.11；其他 CPU 架構請改用對應的 [官方發行檔](https://github.com/neovim/neovim/releases)。

```sh
sudo apt update
sudo apt install -y git curl ripgrep fd-find cmake ninja-build build-essential python3 openjdk-21-jdk libglib2.0-bin xclip
curl -fsSL https://deb.nodesource.com/setup_22.x | sudo -E bash -
sudo apt install -y nodejs
curl -L https://github.com/neovim/neovim/releases/latest/download/nvim-linux-x86_64.tar.gz -o /tmp/nvim-linux-x86_64.tar.gz
sudo tar -C /opt -xzf /tmp/nvim-linux-x86_64.tar.gz
sudo ln -s /opt/nvim-linux-x86_64/bin/nvim /usr/local/bin/nvim
sudo npm install -g tree-sitter-cli
curl -fsSL https://raw.githubusercontent.com/arduino/arduino-cli/master/install.sh | sh
sudo install -m 755 bin/arduino-cli /usr/local/bin/arduino-cli
arduino-cli core update-index
arduino-cli core install arduino:avr
git clone https://github.com/KaitoHina/NeoVim-Configuration.git ~/.config/nvim
nvim
```

Ubuntu 的 `fd-find` 命令名稱是 `fdfind`；Telescope 仍可使用 `rg --files` 搜尋。`gio trash` 由 `libglib2.0-bin` 提供。另請安裝並在終端機選用 [Nerd Font](https://www.nerdfonts.com/font-downloads)。

### Windows（PowerShell 或 CMD）

設定目錄：PowerShell 使用 `$env:LOCALAPPDATA\nvim`；CMD 使用 `%LOCALAPPDATA%\nvim`。以下 `winget` 命令可在 **PowerShell 或 cmd.exe** 執行。安裝結束後，重新開啟所使用的終端機，讓新命令進入 PATH。

```cmd
winget install --exact --id Neovim.Neovim
winget install --exact --id Git.Git
winget install --exact --id BurntSushi.ripgrep.MSVC
winget install --exact --id sharkdp.fd
winget install --exact --id Kitware.CMake
winget install --exact --id Ninja-build.Ninja
winget install --exact --id Python.Python.3.13
winget install --exact --id OpenJS.NodeJS.LTS
winget install --exact --id EclipseAdoptium.Temurin.21.JDK
winget install --exact --id ArduinoSA.CLI
winget install --exact --id MSYS2.MSYS2
```

在 **MSYS2 UCRT64** 終端機安裝 C/C++ 編譯器。若 `pacman -Syu` 要求關閉終端機，重新開啟 UCRT64 後再執行下一行。

```sh
pacman -Syu
pacman -S --needed mingw-w64-ucrt-x86_64-gcc
```

重新開啟終端機後，依照所用的 shell 選擇一組命令。

**PowerShell：**

```powershell
$env:PATH = "C:\msys64\ucrt64\bin;$env:PATH"
npm install -g tree-sitter-cli trash-cli
arduino-cli core update-index
arduino-cli core install arduino:avr
git clone https://github.com/KaitoHina/NeoVim-Configuration.git "$env:LOCALAPPDATA\nvim"
nvim
```

**CMD：**

```cmd
set "PATH=C:\msys64\ucrt64\bin;%PATH%"
npm install -g tree-sitter-cli trash-cli
arduino-cli core update-index
arduino-cli core install arduino:avr
git clone https://github.com/KaitoHina/NeoVim-Configuration.git "%LOCALAPPDATA%\nvim"
nvim
```

Windows 也請安裝並在終端機選用 [Nerd Font](https://www.nerdfonts.com/font-downloads)。若 MSYS2 安裝在其他位置，調整上方 PATH；執行 `gcc --version`、`cmake --version`、`java -version` 確認命令可用。上方 `set` / `$env:PATH` 只作用於目前終端機；要讓之後每次開啟 Neovim 都能編譯 Tree-sitter 或 fzf，請將 MSYS2 的 `ucrt64\bin` 永久加入使用者 PATH。

### WSL2（Ubuntu 24.04）

WSL 內的 Neovim 是 **Linux 版本**，設定目錄為 WSL 使用者的 `~/.config/nvim`，不與 Windows 的 `%LOCALAPPDATA%\nvim` 共用。在 Windows PowerShell 或 CMD 執行以下命令；若要求重新開機，完成後打開 Ubuntu 並建立 Linux 使用者。

```cmd
wsl --install -d Ubuntu-24.04
```

接著在 **Ubuntu 終端機**完整執行上方「Linux（Ubuntu 24.04 x86_64 範例）」的命令區塊，依照該區塊安裝依賴、複製設定並啟動 `nvim`。專案建議放在 WSL 的 Linux 家目錄。系統剪貼簿使用 `xclip`，需要 WSLg 圖形環境；Nerd Font 則安裝並選用於 Windows Terminal。

WSL 要連接實體 Arduino USB 裝置，還需在 Windows 安裝 [usbipd-win](https://learn.microsoft.com/windows/wsl/connect-usb)：

```powershell
winget install --exact --id dorssel.usbipd-win
```

重新開啟 **系統管理員 PowerShell**，列出裝置並輸入 Arduino 的 BUSID；命令會綁定裝置並連接到 WSL：

```powershell
usbipd list
$busid = Read-Host "輸入 Arduino 裝置的 BUSID"
usbipd bind --busid $busid
usbipd attach --wsl --busid $busid
```

然後在 Ubuntu 中執行 `arduino-cli board list`；若序列埠權限不足，可執行 `sudo usermod -aG dialout "$USER"`，登出再登入 WSL。

首次啟動會透過 lazy.nvim 和 Mason 安裝外掛與工具；等待安裝結束，關閉並重新開啟 Neovim。`nvim-treesitter` 和 Telescope fzf 原生模組需要 C 編譯器。原生 Windows 的 Arduino 功能使用 Arduino CLI 命令，提供 `:ArduinoChooseBoard`、`:ArduinoChoosePort`、`:ArduinoVerify`、`:ArduinoUpload`、`:ArduinoSerial` 等操作；macOS、Linux 與 WSL 使用 vim-arduino。其他板型請改用相應的 `arduino-cli core install <核心名稱>`。

## ⚠️ Important Notes (重要注意事項)

- **圖示 (Icons):** 所有 UI (lualine, bufferline, nvim-tree) 皆已預設強制啟用圖示，無需另外設定變數。請務必安裝 Nerd Fonts。
- **Java:** Java 專案應為基於 Maven/Gradle 的專案 (含有 `pom.xml` 或 `build.gradle`)。
- **JDTLS:** 固定使用 Eclipse 官方 JDTLS 1.55.0 milestone；請以 JDK 21–24 啟動，建議 JDK 21。優先使用 `JDTLS_JAVA_HOME`；macOS 其次使用 Homebrew `openjdk@21`；再使用 `JAVA_HOME`，最後從 PATH 尋找 `java`。已有其他版本 JDTLS 時，請執行 `:MasonUninstall jdtls`，然後 `:MasonInstall jdtls`。本地 Mason registry 固定安裝來源及版本。
- **Arduino `.ino` 高亮:** 保留 `arduino` filetype 供 Arduino LSP 使用，同時以 C++ Tree-sitter 解析語法；只有 `.ino` 視窗的一般變數會使用較明顯的淡紫色，原本的 `.cpp` 配色不變。Arduino LSP 目前沒有提供 semantic tokens，因此高亮依語法分類，不會辨識每個變數的語意角色。
- **Arduino 函式庫草稿:** 開啟帶有 `library.properties` 的函式庫專案內的 `.ino`（包括 `examples/`、`test/` 等目錄）時，Verify／Upload 和 C/C++ 編譯資料庫會使用同一專案的函式庫原始碼，避免誤用 sketchbook 內同名但內容不同的已安裝版本。一般獨立草稿仍按 Arduino CLI 的正常函式庫搜尋規則編譯。若函式庫在專案外，可設 `vim.g.arduino_library_paths = { "/path/to/library" }` 指定額外的函式庫目錄（Windows 也適用）；macOS／Linux 上原有的 `g:arduino_cli_args` 額外參數會保留。
- **Java 格式化 (google-java-format):** Java 存檔時由 **conform.nvim** 呼叫 `google-java-format` 自動排版（僅限 Java，其他語言照舊走 LSP）。
  - 工具由 Mason 自動安裝：可透過 `:Mason` 查看實際安裝位置
  - 設定檔：`lua/plugins/conform.lua`
  - JDT-LS 內建格式化已關閉（`java.format.enabled = false`），避免兩套格式化互相打架
  - 手動格式化：`<leader>cf`
- **Inlay Hints (Java):** 本配置會在 JDTLS 完成啟動（ServiceReady）後自動啟用 inlay hints；若沒有自動顯示，可使用 `<leader>cH` 手動切換顯示或重啟 JDTLS。常見排錯步驟：
  1. 確認 Neovim 版本支援 `vim.lsp.inlay_hint`（建議 Neovim >= 0.10）。
  2. 重新啟動 JDTLS（重開該專案的 Java 檔或使用 LSP 重新啟動指令）。
  3. 確認 Mason 安裝的 `jdtls` 為設定指定的 1.55.0 版本。
  4. 若仍看不到，暫時可在 buffer 內用 `<leader>cH` 手動開啟。
- **外部依賴:** 依照上方對應平台的命令安裝；系統命令需在 Neovim 的 PATH 中可找到。
- **首次啟動:** 插件會自動安裝。如果安裝失敗，請執行 `:Lazy sync`。
- **安裝狀態:** `lazy-lock.json` 記錄測試過的外掛版本。Mason 的 LSP 安裝由 `mason-lspconfig` 在互動式 Neovim 中自動執行；headless 測試請使用 `:MasonInstall`。
- **Mason LSP 伺服器:** 其他語言伺服器請透過 `:Mason` 手動安裝。

---

## Neovim Plugins & Keymaps Guide (插件與快捷鍵指南)

本區塊提供 `lua/plugins` 目錄下已安裝之 Neovim 插件的概覽。

> **注意:** 你的 `<leader>` 鍵已映射為 *空白 (Space) 鍵*。

## Global

> 以下快捷鍵與特定插件無關，屬於 Neovim 全域配置。所有 `<leader>` 鍵均映射為 **空白鍵**。

### 1. Insert Mode

| 快捷鍵 | 功能 | 說明 |
|--------|------|------|
| `jk` | 退出插入模式 | 取代 `Esc`，手指不離開主鍵盤區 |
| `Ctrl s` | 儲存目前檔案 | 方便在插入模式下快速儲存 |
| `Shift Tab` | 向左縮排 | 快速調整縮排排版 |

### 2. Normal Mode

| 快捷鍵 | 功能 | 說明 |
|--------|------|------|
| `Ctrl s` | 儲存目前檔案 | |
| `<leader>nh` | 取消搜尋高亮 | 清除 `/` 或 `?` 搜尋後的高亮標記 |
| `Ctrl h` | 切換到上一個 Buffer | 類似瀏覽器標籤頁的左側切換 |
| `Ctrl l` | 切換到下一個 Buffer | 類似瀏覽器標籤頁的右側切換 |
| `Tab` | 向右縮排 | 保留原始排版快速縮排 |
| `Shift Tab` | 向左縮排 | 保留原始排版快速縮排 |
| `Shift A` | 在行尾附加文字 |
| `Shift I` | 在行首插入文字 |
| `Shift S` | 清除整行並開始輸入 |
| `{` / `}` | 跳至上/下一段（空白行分隔） | |
| `gg` / `G` | 跳至檔頭 / 檔尾 | |
| `%` | 跳至對應括號 | |

### 3. Visual Mode

| 快捷鍵 | 功能 | 說明 |
|--------|------|------|
| `J` | 將選取行向下移動一行 | 保持視覺模式，可連續移動 |
| `K` | 將選取行向上移動一行 | 保持視覺模式，可連續移動 |
| `Tab` | 向右縮排 | 視覺模式下快速向右縮排，並保持選中狀態 |
| `Shift Tab` | 向左縮排 | 視覺模式下快速向左縮排，並保持選中狀態 |

### 4. Window Management（視窗管理）

> 所有視窗快速鍵均在正常模式下生效。

| 快捷鍵 | 功能 | 備註 |
|--------|------|------|
| `<leader>sv` | 水平新增視窗 | (Vertical Split) 左右並排兩個視窗 |
| `<leader>sh` | 垂直新增視窗 | (Horizontal Split) 上下堆疊兩個視窗 |
| `<leader>h` | 跳轉到左側視窗 | |
| `<leader>j` | 跳轉到下方視窗 | |
| `<leader>k` | 跳轉到上方視窗 | |
| `<leader>l` | 跳轉到右側視窗 | |

---

### 5. 其他通用操作

| 操作 | 說明 |
|------|------|
| `:w` 或 `Ctrl s` | 儲存檔案 |
| `:q` | 關閉目前視窗 |
| `:qa` | 退出 Neovim |
| `:e <filename>` | 開啟檔案 |
| `<leader>T` | 打開底部終端機 | 
| `Ctrl l` | 清空終端畫面 |

## 🧭 Navigation & UI (檔案與視覺導航)

### 1. Nvim-Tree (`nvim-tree.lua`)
Neovim 的檔案總管樹狀視圖。

| 快捷鍵 | 功能 |
|--------|------|
| `<leader>e` | 開啟或關閉檔案總管側邊欄 |
| `d` | 從「永久刪除」改為「移動到回收站」 |
| `<leader>[` | 將目前目錄的父目錄設為根目錄 |
| `<leader>]` | 將遊標所在目錄設為根目錄 |
| `I` | 切換 Git 忽略檔案的顯示與隱藏 |
| `H` | 切換顯示隱藏文件 |

> 預設已顯示被 Git 忽略的檔案與隱藏文件（`filters.git_ignored = false`、`dotfiles = false`），可用 `I` / `H` 即時切換。

### 2. Telescope (`telescope.lua`)
高度可擴展且極速的模糊搜尋工具。

| 快捷鍵 | 功能 |
|--------|------|
| `<leader>ff` | 尋找檔案 (Find Files) |
| `<leader>fg` | 全局搜尋 (Live Grep) |
| `<leader>fw` | 搜尋游標所在單字 (Grep String) |
| `<leader>f/` | 在目前 Buffer 中搜尋 (Current Buffer Fuzzy Find) |
| `<leader>fd` | 尋找診斷訊息 (Diagnostics) |
| `<leader>fr` | 恢復上一次的搜尋 (Resume) |
| `<leader>f.` | 尋找最近開啟過的檔案 (Oldfiles) |
| `<leader>fb` | 尋找已開啟的 Buffer |

### 3. Bufferline (`bufferline.lua`)
在編輯器頂部提供美觀的 Buffer 標籤頁。

| 快捷鍵 | 功能 |
|--------|------|
| `Ctrl l` | 切換到下一個 Buffer (右側標籤) |
| `Ctrl h` | 切換到上一個 Buffer (左側標籤) |

### 4. Lualine (`lualine.lua`) & Theme (`theme.lua`)
- **Lualine**: 提供底部快速且高度可自訂的狀態列。
- **Theme**: 管理色彩主題。(自動生效)

### 5. Which-Key (`whichkey.lua`)
顯示目前可用快捷鍵與分組提示，讓 `<leader>` 指令更容易記憶與探索。

| 快捷鍵 | 功能 |
|--------|------|
| `<leader>?` | 顯示目前 buffer 可用的 keymaps |

> `which-key` 也會自動整理這些分組提示：`<leader>/`, `<leader>c`, `<leader>d`, `<leader>e`, `<leader>f`, `<leader>g`, `<leader>J`, `<leader>C`, `<leader>w`。

### 6. Dropbar (`dropbar.lua`)

在 winbar（視窗頂部）顯示檔案路徑與 LSP 符號的麵包屑導航。

| 操作     | 功能                                 |
|----------|--------------------------------------|
| 點擊符號 | 彈出下拉選單（hover 不預覽檔案內容） |

> 需 Neovim >= 0.11。

## ⌨️ Coding & Intellisense (程式碼編寫與智慧提示)

### 1. Nvim-Cmp (`cmp.lua`)
Neovim 的代碼補全引擎。

| 快捷鍵 | 功能 |
|--------|------|
| `Tab` | 在補全選單中移動到下一個項目 |
| `Shift Tab` | 在補全選單中移動到上一個項目 |
| `Enter` | 確認選取的補全項目 |
| `Ctrl e` | 取消補全 |
| `Ctrl f` | 補全說明浮窗向下捲動 |
| `Ctrl b` | 補全說明浮窗向上捲動 |

### 2. LSP & Mason (`lspconfig.lua`, `mason.lua`)
整合語言伺服器協定 (LSP)，提供類似 IDE 的功能。

| 快捷鍵 | 功能 |
|--------|------|
| `<leader>cd`| 前往定義 (Go to Definition) |
| `<leader>cD`| 前往宣告 (Go to Declaration) |
| `<leader>cR`| 重新命名變數 (Rename) |
| `<leader>ca`| 程式碼動作 (Code Actions) |
| `<leader>cf`| 格式化檔案 (Format) |
| `<leader>cr`| 列出所有引用 (References) |
| `<leader>ci`| 列出所有實作 (Implementations) |
| `<leader>cH`| 切換 Inlay Hints (Toggle Inlay Hints) |
| `<leader>pe` | 啟用 LSP |
| `<leader>pd` | 停用 LSP |
| `<leader>ps` | 開啟 LSP |
| `<leader>pr` | 重啟 LSP |
| `<leader>Dt` | 切換顯示診斷訊息 |
| `<leader>Di` | 顯示行內診斷訊息 (Line Diagnostics) |
| `<leader>D[` / `<leader>D]` | 移至上一個/下一個診斷訊息 ( Prev/Next Diagnostic ) |

> **格式化 (conform.nvim)：** Java 檔案存檔時自動用 `google-java-format` 排版；其他語言則維持原本的 LSP 格式化。`<leader>cf` 會依檔案類型自動選擇正確的格式化器。

### 3. Pretty Hover (`prettyhover.lua`)
美化 LSP 的懸浮視窗。

| 快捷鍵 | 功能 |
|--------|------|
| `<leader>ch` | 顯示美化後的懸浮提示 (Hover/說明文件) |
| `<leader>K`  | 顯示預設懸浮提示 (Hover) |

### 4. Noice (`noice.lua`)
美化 Neovim 的通知系統。

| 快捷鍵 | 功能 |
|--------|------|
| `<leader>nn` | 查看歷史通知 (Noice History) |
| `<leader>nd` | 清除所有通知 (Dismiss All Notifications) |

### 5. Tree-sitter (`treesitter.lua`)
提供進階的語法高亮。(自動生效)

### 6. Toggleterm (`toggleterm.lua`)

| 快捷鍵 | 功能 |
|--------|------|
| `Ctrl \` | 開啟/關閉浮動終端機 |

## 🛠️ Editing Utilities (實用編輯輔助工具)

### 1. Autopairs (`autopairs.lua`)
自動補全括號與引號。(自動生效)

### 2. Comment (`comment.lua`)
輕鬆註解或取消註解程式碼。

| 快捷鍵 | 功能 |
|--------|------|
| `<leader>/` | 註解或取消註解目前行 |
| `<leader>/` | (在視覺模式) 註解或取消註解選取的區塊 |

### 3. Rainbow (`rainbow.lua`)
以不同顏色顯示嵌套的括號。(自動生效)

### 4. Todo-Comments (`todo-comments.lua`)
高亮顯示並集中管理程式碼中的註解標籤。

| 快捷鍵 | 功能 |
|--------|------|
| `<leader>t]` | 跳轉到檔案內的**下一個** TODO 標籤 |
| `<leader>t[` | 跳轉到檔案內的**上一個** TODO 標籤 |
| `<leader>tf` | 開啟 Telescope 搜尋專案內**所有的** TODO 標籤 |

## ☕ Development Tools (開發環境與工作流)

### 1. Gitsigns (`git.lua`)
在行號旁顯示 Git 差異標記 (`+`, `~`, `-`)。(自動生效)

在 Git 專案中按 `<leader>gT`，可用 Fugitive 開啟包含所有分支的提交樹；輸入 `:q` 關閉該視窗。

### 2. Code Runner (`coderunner.lua`)
快速執行單一程式碼檔案。

| 快捷鍵 | 功能 |
|--------|------|
| `<leader>r` | 執行目前程式碼檔案 |

### 3. LeetCode (`leetcode.lua`)
提供 LeetCode 題目瀏覽、解題、送出與題目資訊面板，適合在 Neovim 內直接刷題。

> 預設語言為 Java，可透過 `<leader>LL` 切換目前題目的語言。

可以透過以下方式開啟 LeetCode

```bash
nvim leetcode.nvim
```
或者在空的 buffer 使用`:Leet`命令 (`<leader>Lm`)

有些指令可以接受可選參數。若要堆疊參數值，請用逗號分隔。,

- Leet list

  ```
  :Leet list status=<status> difficulty=<difficulty>
  ```

- Leet random

  ```
  Leet random status=<status> difficulty=<difficulty> tags=<tags>
  ```

| 快捷鍵 | 功能 |
|--------|------|
| `<leader>Lm` | 開啟 LeetCode Dashboard |
| `<leader>Lr` | 執行目前題目 |
| `<leader>Ls` | 送出目前題目 |
| `<leader>Ld` | 切換題目描述 |
| `<leader>Ll` | 開啟題目清單 |
| `<leader>Li` | 顯示目前題目資訊 |
| `<leader>Lh` | 顯示題目提示 |
| `<leader>Lt` | 測試程式碼 |
| `<leader>Lc` | 開啟目前題目的控制台 |
| `<leader>LL` | 切換目前題目的語言 |
| `<leader>LD` | 開啟每日題目 |
| `<leader>Lx` | 將編輯器程式碼段重設為預設程式碼片段 |
| `<leader>Le` | 關閉 leetcode.nvim |

### 4. Java & Spring Boot Development (`jdtls.lua`, `springboot-nvim.lua`)
提供完整的 Java 開發與 Spring Boot 支援。

| 快捷鍵 (Java) | 功能 |
|---------------|------|
| `<leader>Jo` | 整理 Imports (Organize Imports) |
| `<leader>Jv` | 重構：提取變數 (Extract Variable) |
| `<leader>JC` | 重構：提取常量 (Extract Constant) |
| `<leader>Jt` | 執行目前游標下的測試方法 (Test Method) |
| `<leader>JT` | 執行目前測試類別 (Test Class) |
| `<leader>Ju` | 更新專案設定 (Update Config) |

| 快捷鍵 (Spring Boot) | 功能 |
|----------------------|------|
| `<leader>Jr` | 執行 Spring Boot 專案 |
| `<leader>Jc` | 建立 Java Class |
| `<leader>Ji` | 建立 Java Interface |
| `<leader>Je` | 建立 Java Enum |

### 5. Debugging (`nvim-dap.lua`)
基於 DAP 的程式除錯環境整合。

| 快捷鍵 | 功能 |
|--------|------|
| `<leader>dt` | 切換中斷點 (Toggle Breakpoint) |
| `<leader>ds` | 開始/繼續執行 (Start Debug / Continue) |
| `<leader>dc` | 關閉除錯介面 (Close UI) |
| `<leader>do` | 打開除錯介面 (Open UI) |
| `<leader>dT` | 切換除錯介面 (Toggle UI) |
| `<leader>dr` | 執行到游標處 (Run to Cursor) |
| `<leader>dq` | 強制終止除錯、關閉 UI 並清除相關的終端機 (Quit & Clean) |

### 6. CMake Tools (`cmake.lua`)
提供 C/C++ CMake 專案的 configure、build、run 與 debug 支援。

| 快捷鍵 | 功能 |
|--------|------|
| `<leader>Cg` | Configure / Generate CMake 專案並重新啟動 LSP |
| `<leader>Cb` | Build CMake 專案 |
| `<leader>CB` | Clean + Build |
| `<leader>Cc` | 清除目前 Build Type 的編譯產物；保留建置目錄與 CMakeCache |
| `<leader>Ct` | 選擇 Build Type，接著 Generate、刷新檔案樹與 clangd |
| `<leader>Cr` | Run 目前檔案對應的 CMake target |
| `<leader>Cq` | 快速執行 CMake target |
| `<leader>Cd` | Debug 目前檔案對應的 CMake target |

`build/Debug` 與 `build/Release` 是兩個獨立的建置目錄。選擇 Build Type 後，等待 Generate 完成才會建立或更新對應資料夾；Clean 只執行 CMake 的 `clean` target，不會刪除資料夾。若檔案樹未即時顯示，可按 `R` 重新載入檔案樹。

## 🚀 Neovim 啟動優化指南

1. 啟動 nvim 後輸入 `:Lazy`
2. 按 `shift + p` 查看 nvim 的啟動時間
3. 找出哪些插件啟動耗時較長
4. 設定插件僅在需要時啟動
