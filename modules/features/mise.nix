{ ... }:
{
  flake.homeModules.mise = {
    programs.mise = {
      enable = true;
      enableBashIntegration = true;
    };
  };
}
