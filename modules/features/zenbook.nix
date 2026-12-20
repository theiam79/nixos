{ ... }:
{
  # ASUS Zenbook S14 UX5406AA (Panther Lake).
  flake.nixosModules.zenbook = { pkgs, ... }: {
    # The NixOS default kernel (6.18) is too old for this machine: owners
    # report the GPU failing on 6.19 and working on 7.0, and no internal
    # audio on 7.1. Drop this once the default kernel is 7.2 or newer.
    #   https://bbs.archlinux.org/viewtopic.php?id=313162
    #   https://github.com/thesofproject/linux/issues/5857
    boot.kernelPackages = pkgs.linuxPackages_latest;

    # Without this the brightness controls do nothing once xe takes over.
    boot.kernelParams = [ "xe.enable_dpcd_backlight=1" ];

    # GPU, Wi-Fi and audio DSP all need blobs from linux-firmware/sof-firmware.
    hardware.enableRedistributableFirmware = true;
  };
}
