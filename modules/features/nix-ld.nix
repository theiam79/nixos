{ ... }:
{
  flake.nixosModules.nixLd = { pkgs, ... }: {
    programs.nix-ld.enable = true;
    programs.nix-ld.libraries = [ pkgs.icu ];
  };
}
