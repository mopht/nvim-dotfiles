{ pkgs, lib, inputs, ... }:
let
  mkPlugin =
    pname: src:
    pkgs.vimUtils.buildVimPlugin {
      inherit pname src;
      version = "git";
      doCheck = false;
    };

  everforest-nvim = mkPlugin "everforest-nvim" inputs.everforest-nvim;
  moonbit-nvim = mkPlugin "moonbit.nvim" inputs.moonbit-nvim;
  koka-nvim = mkPlugin "koka.nvim" inputs.koka-nvim;

  configSource = lib.fileset.toSource {
    root = ./.;
    fileset = lib.fileset.unions [
      ./init.lua
      ./lua
      ./ftplugin
    ];
  };
in
{
  neovim = pkgs.neovim-unwrapped;
  initLua = ''require("config")'';

  extraBinPath = with pkgs; [
    ripgrep
    fd
    stylua
    nixfmt
    lua-language-server
    nixd
  ];

  plugins = {
    dev.nvim-config = {
      pure = configSource;
      impure = "~/.config/nvim";
    };

    start =
      (with pkgs.vimPlugins; [
        lz-n
        plenary-nvim
        mini-icons
        nvim-treesitter.withAllGrammars
        rainbow-delimiters-nvim
        nvim-lspconfig
        lazydev-nvim
        oil-nvim
        snacks-nvim
        haskell-tools-nvim
        rustaceanvim
        dropbar-nvim
        mini-statusline
        which-key-nvim
      ])
      ++ [ everforest-nvim ];

    # Pulled in as nixpkgs deps of idris2-nvim / nvim-dap-view, but lazy-loaded via lz.n.
    startAttrs = {
      "nui.nvim" = null;
      "nvim-dap" = null;
    };

    opt =
      (with pkgs.vimPlugins; [
        mini-trailspace
        todo-comments-nvim
        auto-save-nvim
        better-escape-nvim
        tabout-nvim
        nvim-autopairs
        guess-indent-nvim
        mini-surround
        mini-ai
        flash-nvim
        goto-preview
        nui-nvim
        idris2-nvim
        blink-cmp
        friendly-snippets
        conform-nvim
        vim-tmux-navigator
        nvim-dap
        nvim-dap-view
        overseer-nvim
        trouble-nvim
        catppuccin-nvim
        tokyonight-nvim
        onedark-nvim
        gitsigns-nvim
      ])
      ++ [
        koka-nvim
        moonbit-nvim
      ];
  };
}
