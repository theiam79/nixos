{ ... }:
{
  # Package and module come from nixpkgs and home-manager.
  #
  # noctalia only WARNS about settings it does not know, at build time, and
  # then ignores them. After editing or updating, check for warnings with:
  #   noctalia config validate ~/.config/noctalia/config.toml
  flake.homeModules.noctalia = {
    programs.noctalia = {
      enable = true;
      settings = {
        bar.main = {
          position = "top";
          start = [
            "cpu"
            "temp"
            "ram"
            "active_window"
            "media"
          ];
          center = [ "workspaces" ];
          end = [
            "tray"
            "battery"
            "volume"
            "clock"
            "control-center"
          ];
        };

        widget = {
          active_window.max_length = 145;
          media.max_length = 145;
          clock.format = "{:%H:%M %a, %b %d}";
          # Show workspace names, and keep empty workspaces visible.
          workspaces = {
            show_labels = true;
            label_source = "name";
            hide_when_empty = false;
          };
        };

        theme = {
          mode = "dark";
          source = "builtin";
          builtin = "Tokyo-Night";
        };

        shell.font_family = "JetBrainsMono Nerd Font Propo";
        dock.enabled = false;

        # swaylock does this, via swayidle in the niri feature. niri accepts
        # only one locker, so with both on they race at every suspend.
        lockscreen.lock_before_suspend = false;
      };
    };
  };
}
