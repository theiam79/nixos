{ self, ... }:
{
  flake.nixosModules.hodur = {
    imports = with self.nixosModules; [
      ./_hardware.nix

      base
      rtcLocalTime
      unfree

      niri
      firefox
      battery
      windowsBoot
    ];

    networking.hostName = "hodur";
    system.stateVersion = "25.05";

    home-manager.users.tyler = self.homeModules.hodur;

    custom.windowsBoot = {
      enable = true;
      efiUuid = "92D5-3AA7";
    };
  };
}
