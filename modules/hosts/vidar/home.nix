{ self, ... }:
{
  flake.homeModules.vidar = {
    imports = with self.homeModules; [
      shell
      ghostty
      ssh
      git
      packages
      vscode
      zed
      commonstacks
      devInit
      mise
      niri
      noctalia
      pixelShift
      screenOff
      micMuteLed
    ];

    home.username = "tyler";
    home.homeDirectory = "/home/tyler";
    home.stateVersion = "26.11";

    home.file = {
      ".ssh/github.pub".text = ''
        ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIJuClY7Uq0EBvM5DdQq1mTVJzQaqN543Ujk1+vmx010M vidar-github
      '';
      ".ssh/exe.pub".text = ''
        ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIHToIjqb51J1W65JEe19HmVGrSoF8e0EO0lTtnc9/zC8 exe.dev
      '';
    };
  };
}
