{ ... }:
{
  flake.homeModules.micMuteLed =
    { pkgs, lib, ... }:
    let
      script = pkgs.writeShellApplication {
        name = "mic-mute-led";
        runtimeInputs = with pkgs; [
          brightnessctl
          pulseaudio
          wireplumber
        ];
        text = builtins.readFile ../../scripts/mic-mute-led.sh;
      };
    in
    {
      systemd.user.services.mic-mute-led = {
        Unit = {
          Description = "Mic mute key light follows the default source";
          After = [
            "pipewire-pulse.service"
            "wireplumber.service"
          ];
        };
        Service = {
          ExecStart = lib.getExe script;
          ExecStopPost = "${lib.getExe pkgs.brightnessctl} -q -d platform::micmute set 0";
          Restart = "always";
          RestartSec = 2;
        };
        Install.WantedBy = [ "default.target" ];
      };
    };
}
