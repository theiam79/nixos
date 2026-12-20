{ inputs, ... }:
{
  imports = [
    # Adds home-manager options to flake-parts.
    inputs.home-manager.flakeModules.home-manager
  ];

  systems = [ "x86_64-linux" ];

  perSystem = { pkgs, ... }: {
    # Skip generated files, so they can be regenerated verbatim.
    formatter = pkgs.nixfmt-tree.override {
      settings.global.excludes = [ "*/_hardware.nix" ];
    };

    devShells.default = pkgs.mkShell {
      packages = with pkgs; [
        nil
        nixfmt
        nvd
      ];
    };
  };
}
