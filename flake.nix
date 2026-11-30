{
  # Neovim plus what this config calls: ripgrep to search, nil and nixpkgs-fmt for Nix, node and gcc to
  # build plugins, tree-sitter (the CLI) to build parsers. Optional: without Nix, install those yourself.
  # The config is still ~/.config/nvim; the programs also go on nvim's own PATH, behind the system's.
  description = "Neovim with the programs its config calls";

  inputs.nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";

  outputs = { self, nixpkgs }:
    let
      mkPackage = pkgs:
        let tools = with pkgs; [ ripgrep nil nixpkgs-fmt nodejs gcc tree-sitter ];
        in pkgs.symlinkJoin {
          name = "nvim-with-tools";
          paths = [ pkgs.neovim ] ++ tools;
          nativeBuildInputs = [ pkgs.makeWrapper ];
          postBuild = ''
            wrapProgram $out/bin/nvim --suffix PATH : ${pkgs.lib.makeBinPath tools}
          '';
          meta.mainProgram = "nvim";
        };
    in
    {
      lib.mkPackage = mkPackage;
      packages = nixpkgs.lib.genAttrs [ "x86_64-linux" "aarch64-linux" ]
        (system: { default = mkPackage nixpkgs.legacyPackages.${system}; });
    };
}
