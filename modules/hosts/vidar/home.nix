{ self, ... }:
{
  flake.homeModules.vidar = {
    imports = with self.homeModules; [
      shell
      git
      packages
      niri
      noctalia
    ];

    home.username = "tyler";
    home.homeDirectory = "/home/tyler";
    home.stateVersion = "26.11";
  };
}
