{ ... }:
{
  flake.homeModules.pixelShift =
    { pkgs, lib, ... }:
    let
      spacer.type = "mgeldi/pixel-shift:spacer";
    in
    {
      home.packages = [ pkgs.grim ];

      programs.noctalia.settings = {
        plugins.enabled = [ "mgeldi/pixel-shift" ];
        widget = {
          ps_start = spacer;
          ps_center_l = spacer;
          ps_center_r = spacer;
          ps_end = spacer;
        };
        bar.main = {
          start = lib.mkBefore [ "ps_start" ];
          center = lib.mkMerge [
            (lib.mkBefore [ "ps_center_l" ])
            (lib.mkAfter [ "ps_center_r" ])
          ];
          end = lib.mkAfter [ "ps_end" ];
        };
      };
    };
}
