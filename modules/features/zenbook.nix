{ ... }:
{
  flake.nixosModules.zenbook = { pkgs, ... }: {
    boot.kernelPackages = pkgs.linuxPackages_latest;

    boot.kernelParams = [ "xe.enable_dpcd_backlight=1" ];

    hardware.enableRedistributableFirmware = true;
  };
}
