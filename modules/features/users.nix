{ ... }:
{
  flake.nixosModules.users = { pkgs, ... }: {
    users.users.tyler = {
      isNormalUser = true;
      extraGroups = [
        "wheel"
        "networkmanager"
      ];
      # Pinned so home directories keep their ownership across reinstalls.
      uid = 1000;
    };

    environment.systemPackages = with pkgs; [
      vim
      wget
      git
    ];
  };
}
