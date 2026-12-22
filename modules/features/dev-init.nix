{ ... }:
{
  flake.homeModules.devInit =
    { pkgs, ... }:
    {
      home.sessionPath = [ "$HOME/.cargo/bin" ];
      programs.direnv = {
        enable = true;
        nix-direnv.enable = true;
        stdlib = ''
          direnv_layout_dir() {
            local id
            id=$(printf '%s' "$PWD" | sha256sum | cut -c1-16)
            echo "''${XDG_STATE_HOME:-$HOME/.local/state}/direnv-layouts/$id-''${PWD##*/}"
          }
        '';
      };

      home.packages = [
        (pkgs.writeShellApplication {
          name = "dev-init";
          runtimeInputs = with pkgs; [
            coreutils
            curl
            direnv
            findutils
            gawk
            git
            gnugrep
            gnused
            gnutar
            gzip
          ];
          text = builtins.readFile ../../scripts/dev-init.sh;
        })
      ];
    };
}
