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
    ];

    networking.hostName = "vidar";

    # The release of the installer this machine was installed from. Never
    # change it afterwards.
    system.stateVersion = "26.11";

    home-manager.users.tyler = self.homeModules.vidar;
  };
}
