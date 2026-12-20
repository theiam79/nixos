{ ... }:
{
  flake.homeModules.screenOff =
    { osConfig, lib, ... }:
    {
      services.swayidle.timeouts = [
        {
          timeout = 300;
          command = "${lib.getExe osConfig.programs.niri.package} msg action power-off-monitors";
        }
      ];
    };
}
