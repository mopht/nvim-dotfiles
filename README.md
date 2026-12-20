# nvim-config

English | [简体中文](README-CN.md)

Personal Neovim configuration packaged with Nix ([mnw](https://github.com/Gerg-L/mnw)) and lazy-loaded via [lz.n](https://github.com/lumen-oss/lz.n). Prefers Neovim 0.12+ built-ins (`vim.lsp.config`, `vim._core.ui2`, native treesitter) over extra framework layers.

## Usage

Requires Nix with flakes enabled and a Nerd Font.

```bash
# Run directly from the Nix store
nix run

# Dev mode: reads Lua files live from ~/.config/nvim without rebuilding
nix run .#dev
# Or drop into a shell with dev-mode nvim on PATH
nix develop

# Build ./result/bin/nvim
nix build

# Update nixpkgs, mnw, and non-nixpkgs plugins
nix flake update
```

`flake.nix` bundles `ripgrep`, `fd`, `stylua`, `nixfmt`, `lua-language-server`, and `nixd` into `extraBinPath`. Project-specific toolchains (`haskell-language-server`, `clangd`, `idris2-lsp`, `swipl`, `moon-lsp`, `guile-lsp-server`, `typescript-language-server`, `lazygit`, `nushell`, `bun`, `cabal`) are expected from the system or project devShell (`direnv`).

## Stack

- **Plugins & grammars**: `mnw` + `lz.n`; `nvim-treesitter.withAllGrammars`, `rainbow-delimiters.nvim`. Plugins absent from `nixpkgs` (`everforest-nvim`, `moonbit.nvim`, `koka.nvim`) are pinned as `flake = false` inputs.
- **LSP & completion**: `nvim-lspconfig` (`vim.lsp.config` / `vim.lsp.enable`), `lazydev.nvim`, `blink.cmp` (nixpkgs prebuilt Rust matcher), `friendly-snippets`, `conform.nvim`.
- **Languages**: `haskell-tools.nvim`, `rustaceanvim`, `idris2-nvim`, `koka.nvim`, `moonbit.nvim`.
- **Navigation & tools**: `snacks.nvim` (picker, explorer, terminal, lazygit, notifier, indent, scroll, words, bigfile, zen/dim), `oil.nvim`, `flash.nvim`, `goto-preview`, `trouble.nvim`, `overseer.nvim` (bun/cabal templates), `nvim-dap` + `nvim-dap-view`, `vim-tmux-navigator`.
- **Editing & UI**: `mini.surround`, `mini.ai`, `mini.icons`, `mini.statusline`, `mini.trailspace`, `nvim-autopairs`, `better-escape.nvim`, `tabout.nvim`, `auto-save.nvim`, `todo-comments.nvim`, `guess-indent.nvim`, `gitsigns.nvim`, `dropbar.nvim`, `which-key.nvim`.
- **Themes**: `everforest` (default), `tokyonight`, `catppuccin`, `onedark`.

## Layout

```text
.
├── flake.nix                  # flake inputs, packages (default / dev), devShell
├── neovim.nix                 # mnw wrapper, plugin list, extraBinPath, devMode
├── flake.lock
├── init.lua                   # entry point -> require("config")
├── ftplugin/haskell.lua
└── lua/
    ├── config/                # init, options, keymaps, highlights, direnv, treesitter, neovide
    ├── load/                  # spec discovery (registry), lz.n adapter (spec), bootstrap (init)
    └── plugins/               # specs grouped by category (editor, language, lsp, tools, ui)
```

Adding a plugin takes two places:

1. Add the derivation to `plugins.start` (eager) or `plugins.opt` (lazy) in `flake.nix`.
2. Add its Lua spec under `lua/plugins/<category>/*.lua`.

`lua/load/registry.lua` discovers every `.lua` file directly inside `lua/plugins/<category>/`. Each file returns one spec or a list of specs:

```lua
return {
    { "folke/flash.nvim", lazy = true, keys = { ... }, opts = {} },
    { "NMAC427/guess-indent.nvim", lazy = true, cmd = { "GuessIndent" }, opts = {} },
}
```

- `name` defaults to the repo name; override it only when it differs from the Nix plugin `pname` (e.g. `catppuccin-nvim`).
- `opts` runs `require(main).setup(opts)`, where `main` defaults to `name` without `.nvim`.
- `config` runs after `opts`; `keys` entries with `action` are bound once the plugin loads.
- `lazy = false` specs run at startup ordered by `priority` (default `50`); `lazy = true` specs are handed to `lz.n`.

## Keymaps

Leader is `<Space>`.

### Search, files & terminals

| Key | Action |
| --- | --- |
| `<leader><space>` / `<leader>f` | Smart find / find files |
| `<leader>g` / `<leader>sr` | Live grep / resume last picker |
| `<leader>b` / `<leader>hh` | Buffers / help tags |
| `<leader>sd` / `<leader>ss` / `<leader>sS` | Diagnostics / document symbols / workspace symbols |
| `]]` / `[[` | Next / prev reference (`snacks.words`) |
| `<leader>e` / `-` | Toggle snacks explorer / open parent dir in Oil |
| `<F8>` / `<leader>tn` / `<leader>tm` | Bottom terminal / Nushell float / Lazygit |
| `<C-h/j/k/l>` | Window / tmux navigation |
| `<leader>sv` / `<leader>sh` | Vertical / horizontal split |

### LSP, editing & git

| Key | Action |
| --- | --- |
| `K`, `gra`, `grn`, `grr`, `gri`, `grt`, `grx`, `gO` | Neovim built-in LSP mappings |
| `[d` / `]d`, `[D` / `]D`, `<C-w>d`, `<leader>o` | Diagnostic jumps & float |
| `<leader>=` / `<leader>n` | Format buffer / clear search highlight |
| `J` / `K` (visual) | Move selected lines down / up |
| `s` / `S`, `r` / `R` | Flash jump / treesitter / remote / treesitter search |
| `gpd` / `gpt` / `gpi` / `gpD` / `gP` | Goto-preview definition / type / impl / decl / close all |
| `gsa` / `gsd` / `gsr` | Surround add / delete / replace (`mini.surround`) |
| `]h` / `[h` | Next / prev git hunk |
| `<leader>hs` / `<leader>hr` / `<leader>hS` / `<leader>hR` | Stage / reset hunk or buffer |
| `<leader>hp` / `<leader>hb` / `<leader>hd` | Preview hunk / blame line / diff this |
| `<leader>tt` / `<leader>he` | Todo location list / Haskell eval all |

### Trouble, tasks & debug

| Key | Action |
| --- | --- |
| `<leader>xx` / `<leader>xX` | Workspace / buffer diagnostics |
| `<leader>xs` / `<leader>xL` / `<leader>xl` / `<leader>xq` | Symbols / LSP / loclist / quickfix |
| `<leader>rr` / `<leader>rt` / `<leader>rs` / `<leader>ra` | Overseer run / toggle / shell / task action |
| `<leader>db` / `<leader>dB` | Toggle / conditional breakpoint |
| `<leader>dc` / `<leader>dt` | Continue / terminate |
| `<leader>do` / `<leader>di` / `<leader>dO` | Step over / into / out |
| `<leader>dr` / `<leader>dv` | Toggle REPL / DAP view |

## Notes

- **direnv**: `lua/config/direnv.lua` reloads direnv asynchronously on `:cd`, opening files under `~/Project`, and saving `.envrc` / `flake.nix` / `flake.lock` / `shell.nix` (excluded from `auto-save.nvim`), restarting attached LSPs if the environment changed.
- **Formatting**: manual via `<leader>=`; `conform.nvim` does not run on save.
- **Insert `<Tab>`**: selects next item in `blink.cmp` when the menu is open, jumps snippet placeholders when in a snippet, and otherwise falls back to `tabout`.
- **Large files**: buffers over 10,000 lines disable treesitter highlighting and indent while keeping viewport folds (`lua/config/treesitter.lua`).
- **Oil & explorer**: `oil.nvim` owns directory buffers (`nvim .` and `-`); `snacks.explorer` has its `BufEnter` hook disabled and only opens on `<leader>e`.
- **Gitsigns**: uses Neovim's built-in diff (`diff_opts.internal = true`) so external git diff tools like `difftastic` don't break hunk parsing.
