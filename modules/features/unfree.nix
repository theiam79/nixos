{ ... }:
{
  flake.nixosModules.unfree = { lib, ... }: {
    nixpkgs.config.allowUnfreePredicate =
      pkg:
      builtins.elem (lib.getName pkg) [
        "bws"
        "claude-code"
        "docker-sbx"
        "nvidia-x11"
        "nvidia-settings"
        "nvidia-persistenced"

        "steam"
        "steam-unwrapped"
        "steam-run"
        "steam-original"
      ];
  };
}
