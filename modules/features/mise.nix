{ ... }:
{
  flake.homeModules.mise = {
    programs.mise = {
      enable = true;
      enableBashIntegration = true;
      globalConfig.settings.all_compile = false;
    };
  };
}
