{ self, ... }:
{
  flake.nixosModules.vidar = {
    imports = with self.nixosModules; [
      ./_hardware.nix

      base
      zram

      niri
      firefox
      battery
      keyring
      zenbook
      secureBoot
      howdy

      unfree
      nixLd
      containers
      claude
      dockerSandboxes
      dotnet
      flatpak
      fwupd
    ];

    networking.hostName = "vidar";

    boot.initrd.luks.devices.cryptroot.allowDiscards = true;

    services.howdy.settings.video.device_path =
      "/dev/v4l/by-path/pci-0000:00:14.0-usb-0:5:1.2-video-index0";

    system.stateVersion = "26.11";

    home-manager.users.tyler = self.homeModules.vidar;
  };
}
