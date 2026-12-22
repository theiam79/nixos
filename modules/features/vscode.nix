{ ... }:
{
  flake.homeModules.vscode = { pkgs, ... }: {
    programs.vscode = {
      enable = true;
      profiles.default.extensions = with pkgs.vscode-extensions; [
        rust-lang.rust-analyzer
        mkhl.direnv
      ];
    };
  };
}
