{ ... }:
{
  flake.nixosModules.rgb = { pkgs, ... }: {
    services.hardware.openrgb = {
      enable = true;
      motherboard = "amd";
    };

    hardware.i2c.enable = true;

    environment.systemPackages = [ pkgs.openrgb ];
  };
}
