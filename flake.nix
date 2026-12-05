{
  # Neovim plus what this config calls: ripgrep to search, nil and nixpkgs-fmt for Nix, node and gcc to
  # build plugins, tree-sitter (the CLI) to build parsers. Optional: without Nix, install those yourself.
  # The config is this repo in the store: first on the runtime path (plugin/, queries/, lua/), after/ last,
  # and init.lua by -u, named in $MYVIMRC (-u leaves it unset). The programs go on nvim's own PATH, behind the system's.
  # Without Nix, clone it to ~/.config/nvim.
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
            wrapProgram $out/bin/nvim --suffix PATH : ${pkgs.lib.makeBinPath tools} \
              --add-flags "--cmd 'set rtp^=${self}' --cmd 'set rtp+=${self}/after' -u ${self}/init.lua" \
              --set-default MYVIMRC ${self}/init.lua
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
