{
  description = "Personal Neovim configuration wrapped with mnw and lz.n";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    mnw.url = "github:Gerg-L/mnw";

    everforest-nvim = {
      url = "github:neanias/everforest-nvim";
      flake = false;
    };
    moonbit-nvim = {
      url = "github:moonbit-community/moonbit.nvim";
      flake = false;
    };
    koka-nvim = {
      url = "github:syaiful6/koka.nvim";
      flake = false;
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      mnw,
      ...
    }@inputs:
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "x86_64-darwin"
        "aarch64-darwin"
      ];
      eachSystem = nixpkgs.lib.genAttrs systems;
    in
    {
      packages = eachSystem (
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
          inherit (pkgs) lib vimUtils;

          everforest-nvim = vimUtils.buildVimPlugin {
            pname = "everforest-nvim";
            version = "git";
            src = inputs.everforest-nvim;
            doCheck = false;
          };

          moonbit-nvim = vimUtils.buildVimPlugin {
            pname = "moonbit.nvim";
            version = "git";
            src = inputs.moonbit-nvim;
            doCheck = false;
          };

          koka-nvim = vimUtils.buildVimPlugin {
            pname = "koka.nvim";
            version = "git";
            src = inputs.koka-nvim;
            doCheck = false;
          };

          neovim = mnw.lib.wrap pkgs {
            neovim = pkgs.neovim-unwrapped;

            initLua = ''
              require("config")
            '';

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
                pure = lib.fileset.toSource {
                  root = ./.;
                  fileset = lib.fileset.unions [
                    ./init.lua
                    ./lua
                    ./ftplugin
                  ];
                };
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
                ++ [
                  everforest-nvim
                ];

              # Both are pulled in as nixpkgs dependencies of idris2-nvim / nvim-dap-view,
              # but we lazy-load them via lz.n (and trigger_load them in those specs).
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
          };
        in
        {
          default = neovim;
          dev = neovim.devMode;
        }
      );

      devShells = eachSystem (
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
        in
        {
          default = pkgs.mkShell {
            packages = [ self.packages.${system}.dev ];
          };
        }
      );
    };
}
