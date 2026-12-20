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
    { self, nixpkgs, mnw, ... }@inputs:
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
          default = mnw.lib.wrap { inherit pkgs inputs; } ./neovim.nix;
        in
        {
          inherit default;
          dev = default.devMode;
        }
      );

      devShells = eachSystem (system: {
        default = nixpkgs.legacyPackages.${system}.mkShell {
          packages = [ self.packages.${system}.dev ];
        };
      });
    };
}
