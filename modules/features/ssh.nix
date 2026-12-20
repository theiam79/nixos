{ ... }:
{
  flake.homeModules.ssh = {
    programs.ssh = {
      enable = true;
      enableDefaultConfig = false;
      settings = {
        "github.com" = {
          User = "git";
          IdentityFile = "~/.ssh/github.pub";
          IdentitiesOnly = true;
        };
        "exe.dev *.exe.xyz" = {
          HostKeyAlgorithms = "ssh-ed25519";
          IdentityFile = "~/.ssh/exe.pub";
          IdentitiesOnly = true;
        };
      };
    };
  };
}
