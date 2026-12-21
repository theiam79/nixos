{ ... }:
{
  flake.homeModules.ghostty = {
    programs.ghostty = {
      enable = true;
      settings = {
        font-family = "FiraCode Nerd Font";
        font-size = 11;
        theme = "Dracula";
        window-decoration = false;
        confirm-close-surface = false;
      };
    };
  };
}
