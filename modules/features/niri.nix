{ ... }:
{
  flake.nixosModules.niri = { pkgs, ... }: {
    programs.niri.enable = true;

    services.xserver = {
      enable = true;
      autoRepeatDelay = 200;
      autoRepeatInterval = 35;
    };
    services.displayManager.ly.enable = true;
    services.libinput.enable = true;

    environment.systemPackages = with pkgs; [
      alacritty
      xwayland-satellite
      brightnessctl
      wl-clipboard
    ];
  };

  flake.homeModules.niri =
    {
      config,
      lib,
      pkgs,
      osConfig,
      ...
    }:
    let
      niriDir = "${config.home.homeDirectory}/nixos/config/niri";
    in
    {
      programs.fuzzel.enable = true;

      programs.swaylock.enable = true;

      services.swayidle = {
        enable = true;
        events.before-sleep = "${lib.getExe pkgs.swaylock} -f";
      };

      xdg.configFile."niri".source = config.lib.file.mkOutOfStoreSymlink niriDir;

      home.activation.niriHostConfig = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
        if [ -d ${lib.escapeShellArg niriDir} ]; then
          run ln -sfn "hosts/${osConfig.networking.hostName}.kdl" \
            ${lib.escapeShellArg "${niriDir}/host.kdl"}
        fi
      '';
    };
}
