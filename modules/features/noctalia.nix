{ ... }:
{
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

        lockscreen.lock_before_suspend = false;

        shell.session.actions = [
          {
            action = "lock";
            command = "swaylock -f";
            shortcut = "1";
          }
          {
            action = "logout";
            shortcut = "2";
          }
          {
            action = "lock_and_suspend";
            command = "systemctl suspend";
            shortcut = "3";
          }
          {
            action = "reboot";
            shortcut = "4";
          }
          {
            action = "shutdown";
            variant = "destructive";
            shortcut = "5";
          }
        ];
      };
    };
  };
}
