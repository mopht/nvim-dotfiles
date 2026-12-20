# nvim-config

[English](README.md) | 简体中文

个人 Neovim 配置，用 Nix（[mnw](https://github.com/Gerg-L/mnw)）打包插件与工具链，懒加载走 [lz.n](https://github.com/lumen-oss/lz.n)。尽量直接用 Neovim 0.12+ 原生能力（`vim.lsp.config`、`vim._core.ui2`、内置 treesitter），不套多余框架层。

## 使用

需要启用 Flakes 的 Nix 和一个 Nerd Font。

```bash
# 直接运行（纯 Nix store 配置）
nix run

# 开发模式：直接读取 ~/.config/nvim 下的 Lua，改配置不用重建
nix run .#dev
# 或进入带 dev 模式 nvim 的 shell
nix develop

# 构建到 ./result/bin/nvim
nix build

# 更新 nixpkgs、mnw 和外部插件
nix flake update
```

`flake.nix` 已把 `ripgrep`、`fd`、`stylua`、`nixfmt`、`lua-language-server`、`nixd` 打包进 `extraBinPath`。各语言的工具链（`haskell-language-server`、`clangd`、`idris2-lsp`、`swipl`、`moon-lsp`、`guile-lsp-server`、`typescript-language-server`、`lazygit`、`nushell`、`bun`、`cabal`）由系统或项目 devShell（`direnv`）提供。

## 组成

- **插件与语法**：`mnw` + `lz.n`；`nvim-treesitter.withAllGrammars`、`rainbow-delimiters.nvim`。`nixpkgs` 里没有的插件（`everforest-nvim`、`moonbit.nvim`、`koka.nvim`）作为 `flake = false` input 锁在 `flake.lock`。
- **LSP 与补全**：`nvim-lspconfig`（`vim.lsp.config` / `vim.lsp.enable`）、`lazydev.nvim`、`blink.cmp`（nixpkgs 预编译 Rust matcher）、`friendly-snippets`、`conform.nvim`。
- **语言插件**：`haskell-tools.nvim`、`rustaceanvim`、`idris2-nvim`、`koka.nvim`、`moonbit.nvim`。
- **导航与工具**：`snacks.nvim`（picker、explorer、terminal、lazygit、notifier、indent、scroll、words、bigfile、zen/dim）、`oil.nvim`、`flash.nvim`、`goto-preview`、`trouble.nvim`、`overseer.nvim`（bun/cabal 模板）、`nvim-dap` + `nvim-dap-view`、`vim-tmux-navigator`。
- **编辑与界面**：`mini.surround`、`mini.ai`、`mini.icons`、`mini.statusline`、`mini.trailspace`、`nvim-autopairs`、`better-escape.nvim`、`tabout.nvim`、`auto-save.nvim`、`todo-comments.nvim`、`guess-indent.nvim`、`gitsigns.nvim`、`dropbar.nvim`、`which-key.nvim`。
- **配色**：默认 `everforest`，可选 `tokyonight`、`catppuccin`、`onedark`。

## 结构

```text
.
├── flake.nix                  # flake inputs、packages（default / dev）与 devShell
├── neovim.nix                 # mnw 封装、插件清单、extraBinPath、devMode
├── flake.lock
├── init.lua                   # 入口 -> require("config")
├── ftplugin/haskell.lua
└── lua/
    ├── config/                # init、options、keymaps、highlights、direnv、treesitter、neovide
    ├── load/                  # 扫描插件 spec（registry）、转 lz.n（spec）、启动编排（init）
    └── plugins/               # 按分类放 spec（editor、language、lsp、tools、ui）
```

加一个插件：

1. 在 `flake.nix` 里把包加到 `plugins.start`（启动加载）或 `plugins.opt`（懒加载）。
2. 在 `lua/plugins/<category>/*.lua` 里写对应的 Lua spec。

`lua/load/registry.lua` 会扫描 `lua/plugins/<category>/` 下直接存放的 `.lua` 文件，每个文件返回单个 spec 或 spec 列表：

```lua
return {
    { "folke/flash.nvim", lazy = true, keys = { ... }, opts = {} },
    { "NMAC427/guess-indent.nvim", lazy = true, cmd = { "GuessIndent" }, opts = {} },
}
```

- `name` 默认取仓库名，只在跟 Nix 插件 `pname` 不一致时需要手动指定（比如 `catppuccin-nvim`）。
- `opts` 等价于 `require(main).setup(opts)`，`main` 默认取 `name` 去掉 `.nvim`。
- `config` 在 `opts` 之后执行；带 `action` 的 `keys` 在插件加载后绑定。
- `lazy = false` 在启动时按 `priority`（默认 `50`）顺序执行；`lazy = true` 交给 `lz.n`。

## 快捷键

Leader 为 `<Space>`。

### 查找、文件与终端

| 按键 | 功能 |
| --- | --- |
| `<leader><space>` / `<leader>f` | 智能查找 / 查找文件 |
| `<leader>g` / `<leader>sr` | 实时 grep / 恢复上次搜索 |
| `<leader>b` / `<leader>hh` | 缓冲区 / 帮助标签 |
| `<leader>sd` / `<leader>ss` / `<leader>sS` | 诊断 / 文档符号 / 工作区符号 |
| `]]` / `[[` | 下 / 上一个同类引用（`snacks.words`） |
| `<leader>e` / `-` | 开关 snacks 文件树 / 用 Oil 打开上级目录 |
| `<F8>` / `<leader>tn` / `<leader>tm` | 底部终端 / Nushell 浮窗 / Lazygit |
| `<C-h/j/k/l>` | 窗口 / tmux 导航 |
| `<leader>sv` / `<leader>sh` | 垂直 / 水平分屏 |

### LSP、编辑与 Git

| 按键 | 功能 |
| --- | --- |
| `K`, `gra`, `grn`, `grr`, `gri`, `grt`, `grx`, `gO` | Neovim 默认 LSP 键位 |
| `[d` / `]d`, `[D` / `]D`, `<C-w>d`, `<leader>o` | 诊断跳转与浮窗 |
| `<leader>=` / `<leader>n` | 格式化当前文件 / 清除搜索高亮 |
| `J` / `K`（可视模式） | 下移 / 上移选中行 |
| `s` / `S`, `r` / `R` | Flash 跳转 / Treesitter / 远程 / Treesitter 搜索 |
| `gpd` / `gpt` / `gpi` / `gpD` / `gP` | 浮窗预览定义 / 类型 / 实现 / 声明 / 关闭全部 |
| `gsa` / `gsd` / `gsr` | 环绕添加 / 删除 / 替换（`mini.surround`） |
| `]h` / `[h` | 下 / 上一个 Git 改动块 |
| `<leader>hs` / `<leader>hr` / `<leader>hS` / `<leader>hR` | 暂存 / 重置改动块或整文件 |
| `<leader>hp` / `<leader>hb` / `<leader>hd` | 预览改动块 / 行级 Blame / Diff |
| `<leader>tt` / `<leader>he` | Todo 列表 / Haskell 全部求值 |

### Trouble、任务与调试

| 按键 | 功能 |
| --- | --- |
| `<leader>xx` / `<leader>xX` | 工作区 / 当前文件诊断 |
| `<leader>xs` / `<leader>xL` / `<leader>xl` / `<leader>xq` | 符号 / LSP / 位置列表 / Quickfix |
| `<leader>rr` / `<leader>rt` / `<leader>rs` / `<leader>ra` | Overseer 运行 / 列表 / Shell / 任务操作 |
| `<leader>db` / `<leader>dB` | 断点 / 条件断点 |
| `<leader>dc` / `<leader>dt` | 继续 / 终止 |
| `<leader>do` / `<leader>di` / `<leader>dO` | 单步跳过 / 步入 / 步出 |
| `<leader>dr` / `<leader>dv` | 开关 REPL / DAP 面板 |

## 细节说明

- **direnv**：`lua/config/direnv.lua` 会在 `:cd`、打开 `~/Project` 下文件，以及手动保存 `.envrc` / `flake.nix` / `flake.lock` / `shell.nix` 时异步重载环境并在变量变动时重启 LSP（这些文件已排除出 `auto-save.nvim`）。
- **格式化**：只通过 `<leader>=` 手动触发，`conform.nvim` 不在保存时自动跑。
- **插入模式 `<Tab>`**：补全菜单开着时切下一项，在 snippet 内跳占位符，否则回退给 `tabout`。
- **大文件**：超过 10,000 行的文件会关掉 treesitter 高亮与缩进，只保留视口折叠（`lua/config/treesitter.lua`）。
- **Oil 与文件树**：目录缓冲区（`nvim .` 和 `-`）归 `oil.nvim` 管；`snacks.explorer` 关掉了 `BufEnter` 钩子，只在按 `<leader>e` 时打开。
- **Gitsigns**：强制走 Neovim 内置 diff（`diff_opts.internal = true`），防止外部 diff 工具（如 `difftastic`）导致 hunk 解析失败。
