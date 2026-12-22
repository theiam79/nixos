{ self, ... }:
{
  flake.homeModules.uller = {
    imports = with self.homeModules; [
      shell
      ghostty
      git
      packages
      vscode
      niri
      noctalia
      mise
      secretspec
    ];

    home.username = "tyler";
    home.homeDirectory = "/home/tyler";
    home.stateVersion = "26.05";
  };
}
