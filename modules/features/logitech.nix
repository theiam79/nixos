{ ... }:
{
  flake.nixosModules.logitech = { pkgs, ... }: {
    services.ratbagd.enable = true;

    programs.solaar.enable = true;

    environment.systemPackages = [ pkgs.piper ];
  };
}
