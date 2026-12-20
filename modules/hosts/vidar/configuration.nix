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

      unfree
      nixLd
      containers
      claude
      dockerSandboxes
      dotnet
    ];

    networking.hostName = "vidar";

    system.stateVersion = "26.11";

    home-manager.users.tyler = self.homeModules.vidar;
  };
}
