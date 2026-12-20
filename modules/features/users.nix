{ ... }:
{
  flake.nixosModules.users = { pkgs, ... }: {
    users.users.tyler = {
      isNormalUser = true;
      extraGroups = [
        "wheel"
        "networkmanager"
      ];
      uid = 1000;
    };

    environment.systemPackages = with pkgs; [
      vim
      wget
      git
    ];
  };
}
