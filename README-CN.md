# nvim-config

[English](README.md) | 简体中文

本仓库为个人 Neovim 配置，插件由 Neovim 原生 `vim.pack` 安装与管理，懒加载由 `lz.n` 提供

## 🎯 设计理念

本配置旨在以尽可能低的配置复杂度，提供足够强的开发能力

- 优先使用 Neovim 内置 API，避免叠加额外的抽象层
- 仅在能力缺失或原生实现不划算时使用插件
- 插件 spec 保持显式声明，并按职责归类
- 仅在能显著减少重复或降低维护成本时引入抽象

重点在于以尽可能低的复杂度维持一个可用的开发环境，插件数量随之而定

## ✨ 功能

- **插件管理**：`vim.pack` + `lz.n`
- **LSP**：`nvim-lspconfig` 配一张 `vim.lsp.config` / `vim.lsp.enable` 覆盖表，搭配 `lazydev.nvim` 与 `haskell-tools.nvim`
- **补全**：`blink.cmp`、`friendly-snippets`
- **格式化**：`conform.nvim`，使用 `stylua`、`nixfmt`，并回退到 LSP 格式化
- **Treesitter**：`nvim-treesitter`、`tree-sitter-manager.nvim`、`rainbow-delimiters.nvim`
- **Picker / 终端**：`snacks.nvim`（picker、terminal、explorer、scroll、words）
- **UI**：`which-key.nvim`、`mini.statusline`、`mini.icons`、`dropbar.nvim`；消息与 cmdline 使用 Neovim UI2，通知使用 `snacks.nvim` notifier
- **文件树 / 窗口导航**：`snacks.nvim` explorer、`oil.nvim`、`vim-tmux-navigator`
- **编辑能力**：`flash.nvim`、`goto-preview`、`nvim-autopairs`、`better-escape`、`tabout`、`mini.surround`、`mini.ai`、`auto-save`、`mini.trailspace`、`todo-comments.nvim`、`guess-indent.nvim`；禅模式与聚焦变暗由 `snacks.nvim` 提供（`:ZenMode`、`:Twilight`）
- **语言插件**：`rustaceanvim`、`idris2-nvim`、`koka.nvim`、`moonbit.nvim`
- **Git**：`gitsigns.nvim`
- **诊断**：`trouble.nvim`
- **调试**：`nvim-dap` + `nvim-dap-view`，适配器由语言插件提供；支持 `<leader>d*` 快捷键与 `:Dap*` 系列命令
- **任务运行器**：`overseer.nvim`，内置 bun 和 cabal 模板
- **主题**：默认 `everforest`，可选 `tokyonight`、`catppuccin`、`onedark`
- **GUI**：Neovide 设置
- **环境变量**：`~/Project` 下的文件和 `:cd` 后重新加载 direnv

## ⚙️ 环境要求

- **Neovim >= 0.12.4**（`vim.pack`）
- `git`
- `ripgrep`、`fd`，供 picker 使用
- 一个 Nerd Font
- `cargo`，用于编译 `blink.cmp` 的原生 matcher
- 可选：`direnv`（项目环境）、`lazygit`、`nushell`，以及供 overseer 模板使用的 `bun`、`cabal`

LSP server 在 `lua/plugins/lsp/core.lua` 中声明；可执行文件需在 `PATH` 中：

- Haskell：`ghcup`、`haskell-language-server`
- C/C++：`clangd`
- Idris2：`idris2-lsp`
- Prolog：`swipl`
- Nix：`nixd`
- MoonBit：`moon`、`moon-lsp`
- Scheme：`guile-lsp-server`
- TypeScript：`typescript-language-server`
- Lua：`lua-language-server`
- 格式化：`stylua`、`nixfmt`

## 📦 安装

```bash
mv ~/.config/nvim ~/.config/nvim.bak
git clone git@github.com:MoYu-CL/nvim-dotfiles.git ~/.config/nvim
nvim
```

首次启动时 `vim.pack` 会安装缺失插件，解析后的版本记录在 `nvim-pack-lock.json`。首次启动还会编译 `blink.cmp` 的原生 fuzzy matcher

常用命令：

```vim
:PackUpdate          " 更新全部插件
:PackUpdate <name>   " 更新单个插件
:PackClean           " 删除 registry 中没有的插件
```

`:PackClean` 会删除所有不在 registry 里的插件，并重写 `nvim-pack-lock.json`；执行后请检查它报告的删除列表。

## 📁 目录结构

```text
~/.config/nvim/
├── .editorconfig
├── .gitignore
├── .luarc.json
├── .stylua.toml
├── README.md
├── README-CN.md
├── init.lua
├── nvim-pack-lock.json
├── ftplugin/
│   └── haskell.lua
└── lua/
    ├── config/
    │   ├── direnv.lua
    │   ├── highlights.lua
    │   ├── keymaps.lua
    │   ├── neovide.lua
    │   ├── options.lua
    │   └── treesitter.lua
    ├── load/
    │   ├── init.lua
    │   ├── install.lua
    │   ├── registry.lua
    │   └── spec.lua
    └── plugins/
        ├── lib/
        │   └── deps.lua
        ├── editor/
        │   ├── buffers.lua
        │   ├── edit.lua
        │   └── motions.lua
        ├── language/
        │   └── languages.lua
        ├── lsp/
        │   ├── completion.lua
        │   └── core.lua
        ├── navigation/
        │   └── tmux.lua
        ├── tools/
        │   ├── dap.lua
        │   ├── oil.lua
        │   ├── overseer.lua
        │   ├── overseer/
        │   │   └── templates.lua
        │   ├── snacks.lua
        │   └── trouble.lua
        ├── treesitter/
        │   └── core.lua
        └── ui/
            ├── colorscheme.lua
            ├── gitsigns.lua
            ├── status.lua
            └── which-key.lua
```

## 🧩 插件组织方式

`lua/load/registry.lua` 加载 `lua/plugins/<category>/` 下直接存在的每个 `.lua` 文件。每个文件返回一个 spec 表或一组 spec：

```lua
return {
    { "folke/flash.nvim", lazy = true, keys = { ... }, opts = {} },
    { "NMAC427/guess-indent.nvim", lazy = true, cmd = { "GuessIndent" }, opts = {} },
}
```

spec 字段：

- 第一个元素：仓库地址，`owner/repo` 或完整 URL；`name` 默认取仓库名，只有不一致时才需要覆盖（例如 `catppuccin/nvim` 需要 `name = "catppuccin"`）
- `lazy = false`：由 `vim.pack` 登记，启动时由 `lz.n` 加载
- `lazy = true`：由 `cmd`、`keys`、`event`、`ft` 或 `colorscheme` 触发加载
- `opts`：等价于 `require(main).setup(opts)`
- `main`：`opts` 对应的模块名，默认取插件名去掉 `.nvim` 后缀
- `config`：在 `opts` 之后执行的 setup 代码
- `priority`：eager spec 的加载顺序，数值越大越先加载（默认 50）
- `colorscheme`：启动主题，同时作为 `:colorscheme <name>` 的触发器
- 带 `action` 的 `keys`：插件加载后绑定该映射

`lua/load/init.lua` 先把 `lz.n` 加入 runtimepath，用 `vim.pack` 登记全部插件但不加载，应用主题，然后把 spec 交给 `lz.n`：eager spec 立即加载，lazy spec 注册触发器

- `lua/load/install.lua`：登记插件、构建钩子、`:PackUpdate`、`:PackClean`
- `lua/load/registry.lua`：spec 发现
- `lua/load/spec.lua`：把 registry spec 转成 `lz.n` spec，执行 `opts` 与 `config`
- `lua/config/treesitter.lua`：高亮、缩进与折叠

## ⌨️ 快捷键

leader 键为 `<Space>`

### 查找 / 终端

| 按键 | 说明 |
| --- | --- |
| `<leader><space>` | 智能查找文件 |
| `<leader>f` | 查找文件 |
| `<leader>g` | 实时 grep |
| `<leader>b` | 切换缓冲区 |
| `<leader>hh` | 帮助标签 |
| `<leader>sr` | 恢复上次搜索 |
| `<leader>sd` | 搜索诊断 |
| `<leader>ss` / `<leader>sS` | 文档 / 工作区 LSP 符号 |
| `]]` / `[[` | 下 / 上一个同类引用（`snacks.words`） |
| `<F8>` | 开关底部终端 |
| `<leader>tn` | Nushell 浮窗 |
| `<leader>tm` | Lazygit |

### LSP / 编辑

| 按键 | 说明 |
| --- | --- |
| `<leader>=` | 格式化当前缓冲区 |
| `K` | 有 LSP 客户端时悬浮文档；无客户端时走原生 `K`（keywordprg / `:help` 标签） |
| `gra` / `grn` / `grr` | 代码操作 / 重命名 / 引用 |
| `gri` / `grt` / `grx` / `gO` | 实现 / 类型定义 / codelens / 文档符号 |
| `[d` / `]d`、`[D` / `]D` | 上 / 下一个诊断，缓冲区首个 / 末个诊断 |
| `<C-w>d` | 光标处诊断 |
| `<leader>o` | 诊断浮窗 |
| `J` / `K`（可视模式） | 向下 / 向上移动选中行 |
| `<leader>e` | 开关 snacks 文件树 |
| `-` | 用 Oil 打开上级目录 |
| `<leader>sv` / `<leader>sh` | 垂直 / 水平分屏 |
| `<leader>n` | 清除搜索高亮 |
| `<leader>tt` | Todo 位置列表 |
| `<leader>he` | Haskell 求值全部 |
| `gsa` / `gsd` / `gsr` | 环绕添加 / 删除 / 替换（`mini.surround`） |
| `]h` / `[h` | 下 / 上一个 Git 改动块 |
| `<leader>hs` / `<leader>hr` | 暂存 / 重置当前改动块 |
| `<leader>hS` / `<leader>hR` | 暂存 / 重置当前缓冲区 |
| `<leader>hp` / `<leader>hb` / `<leader>hd` | 预览改动块 / 行级 Blame / Diff |

`gr*`、`K` 与诊断跳转由 Neovim / `nvim-lspconfig` 默认提供；`lua/plugins/lsp/core.lua` 只设置自定义 server 覆盖项与 `vim.diagnostic` 选项

### 调试

| 按键 | 说明 |
| --- | --- |
| `<leader>db` / `<leader>dB` | 开关断点 / 条件断点 |
| `<leader>dc` / `<leader>dt` | 继续运行 / 终止调试 |
| `<leader>do` / `<leader>di` / `<leader>dO` | 单步跳过 / 步入 / 步出 |
| `<leader>dr` / `<leader>dv` | 开关 REPL / DAP 面板 |

### Trouble

| 按键 | 说明 |
| --- | --- |
| `<leader>xx` | 工作区诊断 |
| `<leader>xX` | 当前缓冲区诊断 |
| `<leader>xs` | 符号列表 |
| `<leader>xL` | LSP 引用 / 定义 |
| `<leader>xl` | 位置列表 |
| `<leader>xq` | quickfix 列表 |

### 任务运行器

| 按键 | 说明 |
| --- | --- |
| `<leader>rr` | 运行任务 |
| `<leader>rt` | 开关任务列表 |
| `<leader>rs` | 运行 shell 命令 |
| `<leader>ra` | 对任务执行操作 |

### Flash / 预览

| 按键 | 说明 |
| --- | --- |
| `s` / `S` | Flash 跳转 / Treesitter |
| `r` / `R` | 远程 Flash（operator-pending）/ Treesitter 搜索（可视模式） |
| `gpd` / `gpt` / `gpi` / `gpD` | Goto preview 定义/类型/实现/声明 |
| `gP` | 关闭全部预览 |
| `<C-h>` / `<C-j>` / `<C-k>` / `<C-l>` | 窗口 / tmux 导航 |

## 🛠 自定义

- 选项：`lua/config/options.lua`
- 快捷键：`lua/config/keymaps.lua`
- 斜体：`lua/config/highlights.lua`
- 状态栏透明：`lua/plugins/ui/status.lua`
- Neovide：`lua/config/neovide.lua`
- direnv：`lua/config/direnv.lua`
- LSP server：`lua/plugins/lsp/core.lua`
- 格式化器：`lua/plugins/lsp/core.lua`
- 任务模板：`lua/plugins/tools/overseer/templates.lua`
- DAP：`lua/plugins/tools/dap.lua`
- 新增插件：在 `lua/plugins/<category>/` 下新建文件
- 主题：`lua/plugins/ui/colorscheme.lua`

## 备注

- 插件安装位置：`stdpath("data")/site/pack/core/opt/`
- 版本锁定在 `nvim-pack-lock.json`
- 新增 spec 后，下次启动会安装对应插件；`:PackUpdate` 也会执行构建钩子
- `lz.n` 在 `lua/load/init.lua` 中加入，不在 `lua/plugins/` 里
- 主题插件在任何其它插件加载之前被加载并应用
- `blink.cmp` 在 `InsertEnter` 时加载；原生 matcher 由 `lua/load/install.lua` 的 `PackChanged` 钩子在安装和更新后编译
- UI2 在 `init.lua` 中启用（`require("vim._core.ui2").enable()`），并设置 `cmdheight = 0`
- 通知统一走 `vim.notify` -> `snacks.nvim` notifier
- `:cd`、打开 `~/Project` 下的文件，以及保存 `.envrc`、`flake.nix`、`flake.lock` 或 `shell.nix` 后会异步重新加载 direnv，环境有变化时重启 LSP（上述文件已排除出 `auto-save.nvim`）
- 格式化为手动触发（`<leader>=`），`conform.nvim` 不在保存时运行
- 已开启持久化撤销（`lua/config/options.lua` 中的 `undofile`）：撤销历史跨会话保留，存放在默认的 `undodir` 下
- 共享依赖：`lua/plugins/lib/deps.lua`
- 仓库工具配置：`.stylua.toml`、`.editorconfig`、`.luarc.json`
- `oil.nvim` 是 eager 加载，所以 `nvim .` 与 `-` 都由 Oil 打开目录缓冲区；snacks 文件树（`<leader>e`）关闭了 `explorer.enabled` 跳过 `BufEnter` 钩子，只负责编辑期手动开关
- 插入模式下 `<Tab>`：补全菜单打开时归 `blink.cmp`，在代码片段内优先跳转占位符，否则回退给 `tabout` 跳出右括号
