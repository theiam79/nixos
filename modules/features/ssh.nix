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
          HostKeyAlgorithms = "-*-cert-v01@openssh.com";
          IdentityFile = "~/.ssh/exe.pub";
          IdentitiesOnly = true;
        };
      };
    };
  };
}
