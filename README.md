# nvim-config

English | [简体中文](README-CN.md)

Personal Neovim configuration wrapped with Nix (`mnw`), with lazy loading via `lz.n`

## 🎯 Design Philosophy

This configuration aims to provide strong development capabilities with minimal configuration complexity

- Prefer Neovim's built-in APIs, and avoid adding abstraction layers on top
- Use plugins only for capabilities that are missing or impractical to implement natively
- Keep plugin specifications explicit and organized by responsibility
- Introduce abstractions only when they meaningfully reduce duplication or maintenance cost

Maintaining a capable development environment at low complexity takes priority, and the plugin count follows from that

## ✨ Features

- **Plugin management**: `mnw` (Nix) + `lz.n`
- **LSP**: `nvim-lspconfig` with `vim.lsp.config` / `vim.lsp.enable`, `lazydev.nvim`, `haskell-tools.nvim`
- **Completion**: `blink.cmp` (prebuilt Rust matcher from nixpkgs), `friendly-snippets`
- **Formatting**: `conform.nvim` with `stylua`, `nixfmt` and LSP fallback
- **Treesitter**: `nvim-treesitter.withAllGrammars`, `rainbow-delimiters.nvim`
- **Picker / terminal**: `snacks.nvim` (picker, terminal, explorer, scroll, words)
- **UI**: `which-key.nvim`, `mini.statusline`, `mini.icons`, `dropbar.nvim`; messages and cmdline via Neovim UI2, notifications via the `snacks.nvim` notifier
- **Explorer / navigation**: `snacks.nvim` explorer, `oil.nvim`, `vim-tmux-navigator`
- **Editing**: `flash.nvim`, `goto-preview`, `nvim-autopairs`, `better-escape`, `tabout`, `mini.surround`, `mini.ai`, `auto-save`, `mini.trailspace`, `todo-comments.nvim`, `guess-indent.nvim`; zen mode and focus dimming via `snacks.nvim` (`:ZenMode`, `:Twilight`)
- **Language plugins**: `rustaceanvim`, `idris2-nvim`, `koka.nvim`, `moonbit.nvim`
- **Git**: `gitsigns.nvim`
- **Diagnostics**: `trouble.nvim`
- **Debugging**: `nvim-dap` + `nvim-dap-view`, adapters come from the language plugins; `<leader>d*` keymaps and `:Dap*` commands
- **Task runner**: `overseer.nvim` with bun and cabal templates
- **Colorschemes**: `everforest` (default), `tokyonight`, `catppuccin`, `onedark`
- **GUI**: Neovide settings
- **Environment**: direnv for files under `~/Project` and after `:cd`

## ⚙️ Requirements

- **Nix** with flakes enabled
- A Nerd Font
- Bundled in `flake.nix` (`extraBinPath`): `ripgrep`, `fd`, `stylua`, `nixfmt`, `lua-language-server`, `nixd`
- Optional / project devShell (`direnv`): `haskell-language-server`, `clangd`, `idris2-lsp`, `swipl`, `moon-lsp`, `guile-lsp-server`, `typescript-language-server`, `lazygit`, `nushell`, `bun`, `cabal`

## 📦 Usage

```bash
# Run directly (pure Nix store config)
nix run

# Build to ./result/bin/nvim
nix build

# Dev mode: live-edit Lua files under ~/.config/nvim without rebuilding
nix run .#dev
# or enter devShell with dev-mode nvim on PATH
nix develop

# Update plugins & nixpkgs
nix flake update
```

## 📁 Structure

```text
~/.config/nvim/
├── .editorconfig
├── .gitignore
├── .luarc.json
├── .stylua.toml
├── README.md
├── README-CN.md
├── flake.nix
├── flake.lock
├── init.lua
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

## 🧩 Plugin Layout

`lua/load/registry.lua` loads every `.lua` file directly under `lua/plugins/<category>/`. Each file returns one spec table or a list of specs:

```lua
return {
    { "folke/flash.nvim", lazy = true, keys = { ... }, opts = {} },
    { "NMAC427/guess-indent.nvim", lazy = true, cmd = { "GuessIndent" }, opts = {} },
}
```

Spec fields:

- first element: repository, `owner/repo` or a full URL; `name` defaults to the repository name and only needs to be set when it differs (e.g. `catppuccin/nvim` needs `name = "catppuccin"`)
- `lazy = false`: registered by `vim.pack`, loaded by `lz.n` at startup
- `lazy = true`: loaded by `cmd`, `keys`, `event`, `ft` or `colorscheme`
- `opts`: `require(main).setup(opts)`
- `main`: module that owns `opts`, defaults to `name` without the `.nvim` suffix
- `config`: setup code that runs after `opts`
- `priority`: load order for eager specs, higher first (default 50)
- `colorscheme`: startup theme and `:colorscheme <name>` trigger
- `keys` with `action`: the mapping is bound after the plugin loads

`flake.nix` installs all plugins via `mnw`: eager plugins go in `plugins.start`, lazy plugins go in `plugins.opt`. `lua/load/init.lua` applies the theme, runs eager configs in priority order, and hands lazy specs to `lz.n`:

- `flake.nix` / `flake.lock`: plugin sources, treesitter grammars, `extraBinPath`, and `devMode`
- `lua/load/registry.lua`: spec discovery
- `lua/load/spec.lua`: turn registry specs into `lz.n` specs and run `opts` / `config`
- `lua/config/treesitter.lua`: highlight, indent and folds

## ⌨️ Keymaps

The leader key is `<Space>`

### Find / Terminal

| Key | Description |
| --- | --- |
| `<leader><space>` | Smart Find Files |
| `<leader>f` | Find Files |
| `<leader>g` | Live Grep |
| `<leader>b` | Find Buffers |
| `<leader>hh` | Help Tags |
| `<leader>sr` | Resume Search |
| `<leader>sd` | Diagnostics Picker |
| `<leader>ss` / `<leader>sS` | LSP Document / Workspace Symbols |
| `]]` / `[[` | Next / Prev Reference (`snacks.words`) |
| `<F8>` | Toggle bottom terminal |
| `<leader>tn` | Nushell float |
| `<leader>tm` | Lazygit |

### LSP / Editing

| Key | Description |
| --- | --- |
| `<leader>=` | Format buffer |
| `K` | LSP hover; native `K` (keywordprg / `:help` tag) when no client is attached |
| `gra` / `grn` / `grr` | Code action / rename / references |
| `gri` / `grt` / `grx` / `gO` | Implementation / type definition / codelens / document symbols |
| `[d` / `]d`, `[D` / `]D` | Previous / next diagnostic, first / last in buffer |
| `<C-w>d` | Diagnostics under the cursor |
| `<leader>o` | Diagnostics float |
| `J` / `K` (visual) | Move the selection down / up |
| `<leader>e` | Toggle snacks explorer |
| `-` | Open parent directory with Oil |
| `<leader>sv` / `<leader>sh` | Vertical / horizontal split |
| `<leader>n` | Clear search highlight |
| `<leader>tt` | Todo location list |
| `<leader>he` | Haskell evaluate all |
| `gsa` / `gsd` / `gsr` | Surround add / delete / replace (`mini.surround`) |
| `]h` / `[h` | Next / previous git hunk |
| `<leader>hs` / `<leader>hr` | Stage / reset git hunk |
| `<leader>hS` / `<leader>hR` | Stage / reset buffer |
| `<leader>hp` / `<leader>hb` / `<leader>hd` | Preview hunk / blame line / diff this |

The `gr*`, `K`, and diagnostic motions are Neovim / `nvim-lspconfig` defaults; `lua/plugins/lsp/core.lua` only sets custom server overrides and `vim.diagnostic` options

### Debug

| Key | Description |
| --- | --- |
| `<leader>db` / `<leader>dB` | Toggle / conditional breakpoint |
| `<leader>dc` / `<leader>dt` | Continue / terminate |
| `<leader>do` / `<leader>di` / `<leader>dO` | Step over / into / out |
| `<leader>dr` / `<leader>dv` | Toggle REPL / DAP view |

### Trouble

| Key | Description |
| --- | --- |
| `<leader>xx` | Workspace diagnostics |
| `<leader>xX` | Buffer diagnostics |
| `<leader>xs` | Symbols |
| `<leader>xL` | LSP references/definitions |
| `<leader>xl` | Location list |
| `<leader>xq` | Quickfix list |

### Task runner

| Key | Description |
| --- | --- |
| `<leader>rr` | Run a task |
| `<leader>rt` | Toggle the task list |
| `<leader>rs` | Run a shell command |
| `<leader>ra` | Run an action on a task |

### Flash / Preview

| Key | Description |
| --- | --- |
| `s` / `S` | Flash jump / Treesitter |
| `r` / `R` | Remote Flash (operator-pending) / Treesitter search (visual) |
| `gpd` / `gpt` / `gpi` / `gpD` | Goto preview definition/type/implementation/declaration |
| `gP` | Close all previews |
| `<C-h>` / `<C-j>` / `<C-k>` / `<C-l>` | Window / tmux navigation |

## 🛠 Customization

- Options: `lua/config/options.lua`
- Keymaps: `lua/config/keymaps.lua`
- Italics: `lua/config/highlights.lua`
- Statusline transparency: `lua/plugins/ui/status.lua`
- Neovide: `lua/config/neovide.lua`
- direnv: `lua/config/direnv.lua`
- LSP servers: `lua/plugins/lsp/core.lua`
- Formatters: `lua/plugins/lsp/core.lua`
- Task templates: `lua/plugins/tools/overseer/templates.lua`
- DAP: `lua/plugins/tools/dap.lua`
- Add a plugin: create a file under `lua/plugins/<category>/`
- Colorscheme: `lua/plugins/ui/colorscheme.lua`

## Notes

- Plugins and treesitter grammars are packaged by Nix (`flake.nix` / `flake.lock`) via `mnw`
- Plugins not in `nixpkgs` (`everforest-nvim`, `moonbit.nvim`, `koka.nvim`) are declared as `flake = false` inputs and built with `vimUtils.buildVimPlugin`
- Use `nix run .#dev` (or `nix develop`) to edit Lua files in `~/.config/nvim` live without rebuilding
- The theme plugin is configured and applied before any other plugin config runs
- `blink.cmp` loads on `InsertEnter` with the prebuilt Rust fuzzy matcher from `nixpkgs`
- UI2 is enabled in `init.lua` (`require("vim._core.ui2").enable()`) with `cmdheight = 0`
- Notifications go through `vim.notify` -> `snacks.nvim` notifier
- direnv is reloaded asynchronously on `:cd`, when opening files under `~/Project`, and after saving `.envrc`, `flake.nix`, `flake.lock` or `shell.nix` (excluded from `auto-save.nvim`); LSP restarts when the environment changes
- Formatting is manual (`<leader>=`); `conform.nvim` does not format on save
- Persistent undo is on (`undofile` in `lua/config/options.lua`): undo history survives restarts and lives in the default `undodir`
- Shared dependencies: `lua/plugins/lib/deps.lua`
- Repo tooling: `.stylua.toml`, `.editorconfig`, `.luarc.json`
- `oil.nvim` is eager, so `nvim .` and `-` both open a directory buffer with Oil; the snacks explorer (`<leader>e`) has `explorer.enabled = false` so it skips the `BufEnter` hook and acts only as the in-editor toggle
- In insert mode `<Tab>` belongs to `blink.cmp` while the menu is open, advances snippet placeholders when inside a snippet, and otherwise falls back to `tabout`
