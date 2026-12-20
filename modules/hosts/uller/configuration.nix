{ self, ... }:
{
  flake.nixosModules.uller = {
    imports = with self.nixosModules; [
      ./_hardware.nix

      base
      rtcLocalTime
      unfree
      zram

      niri
      firefox
      nvidia
      steam
      rgb
      logitech

      nixLd
      keyring
      containers

      secureBoot
      rebootToWindows
    ];

    networking.hostName = "uller";

    system.stateVersion = "26.05";

    home-manager.users.tyler = self.homeModules.uller;

    custom.rebootToWindows.enable = true;

    boot.supportedFilesystems = [ "ntfs" ];

    fileSystems."/mnt/bulk" = {
      device = "/dev/disk/by-uuid/706AFA166AF9D8B4";
      fsType = "ntfs3";
      options = [
        "uid=1000"
        "gid=100"
        "umask=0022"
        "nofail"
        "x-systemd.automount"
      ];
    };
  };
}
