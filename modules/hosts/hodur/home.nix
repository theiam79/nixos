{ self, ... }:
{
  flake.homeModules.hodur = {
    imports = with self.homeModules; [
      shell
      ghostty
      git
      packages
      vscode
      niri
      noctalia
    ];

    home.username = "tyler";
    home.homeDirectory = "/home/tyler";
    home.stateVersion = "25.05";
  };
}
