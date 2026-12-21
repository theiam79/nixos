{ ... }:
{
  flake.homeModules.packages = { pkgs, ... }: {
    home.packages = with pkgs; [
      neovim
      ripgrep
      tree
      nil
      nixfmt
      nodejs
      gcc
      bitwarden-desktop
      nvd
      discord
    ];
  };
}
