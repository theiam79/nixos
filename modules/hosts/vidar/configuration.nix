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
      restic
    ];

    networking.hostName = "vidar";

    boot.initrd.luks.devices.cryptroot.allowDiscards = true;

    services.howdy.settings.video.device_path =
      "/dev/v4l/by-path/pci-0000:00:14.0-usb-0:5:1.2-video-index0";

    custom.resticBackup = {
      enable = true;
      repository = "s3:http://garage.internal:3900/vidar-restic";
      secrets = {
        accessKeyId = "dae54144-49d2-4457-b069-b52601786dcc";
        secretAccessKey = "1c15857a-2f9a-4b91-b1dd-b52601788b24";
        password = "a39423eb-51ef-4113-86cc-b5260178e210";
      };
    };

    system.stateVersion = "26.11";

    home-manager.users.tyler = self.homeModules.vidar;
  };
}
