{ ... }:
{
  flake.homeModules.secretspec = { pkgs, ... }: {
    home.packages = [ pkgs.secretspec ];
  };
}
