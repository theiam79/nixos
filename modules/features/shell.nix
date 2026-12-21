{ ... }:
{
  flake.nixosModules.shell = { pkgs, ... }: {
    programs.zsh.enable = true;
    users.users.tyler.shell = pkgs.zsh;
  };

  flake.homeModules.shell =
    { config, ... }:
    {
      home.shellAliases = {
        btw = "echo Doing this all by hand, btw";
      };

      home.sessionVariables = {
        SSH_AUTH_SOCK = "$HOME/.bitwarden-ssh-agent.sock";
      };

      programs.bash.enable = true;

      programs.zsh = {
        enable = true;
        dotDir = "${config.xdg.configHome}/zsh";
        autosuggestion.enable = true;
        syntaxHighlighting.enable = true;
        history = {
          size = 50000;
          save = 50000;
          ignoreDups = true;
          ignoreSpace = true;
          share = true;
        };
      };

      programs.oh-my-posh = {
        enable = true;
        configFile = "${config.home.homeDirectory}/nixos/config/oh-my-posh/theme.json";
      };

      programs.atuin = {
        enable = true;
        flags = [ "--disable-up-arrow" ];
        settings = {
          sync_address = "https://atuin.tylerhundley.dev";
          auto_sync = true;
          sync_frequency = "5m";
        };
      };

      programs.zoxide.enable = true;

      programs.fzf = {
        enable = true;
        historyWidget.command = "";
      };
    };
}
