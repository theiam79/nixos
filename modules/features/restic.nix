{ ... }:
{
  flake.nixosModules.restic =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      cfg = config.custom.resticBackup;
      home = config.users.users.${cfg.user}.home;
      secretsDir = "/run/restic-secrets";
      fetchSecrets = pkgs.writeShellApplication {
        name = "restic-secrets";
        runtimeInputs = with pkgs; [
          bws
          coreutils
          jq
        ];
        text = builtins.readFile ../../scripts/restic-secrets.sh;
      };
    in
    {
      options.custom.resticBackup = {
        enable = lib.mkEnableOption "restic backups of a user's home to S3, with secrets from Bitwarden Secrets Manager";

        user = lib.mkOption {
          type = lib.types.str;
          default = "tyler";
          description = "User whose home directory is backed up.";
        };

        repository = lib.mkOption {
          type = lib.types.str;
          example = "s3:http://garage.internal:3900/vidar-restic";
          description = "restic repository URL.";
        };

        region = lib.mkOption {
          type = lib.types.str;
          default = "garage";
          description = "S3 region the server expects.";
        };

        bwsTokenFile = lib.mkOption {
          type = lib.types.path;
          default = "/etc/bws/${config.networking.hostName}.token";
          description = "Root-only file holding the Bitwarden Secrets Manager machine-account access token.";
        };

        secrets = {
          accessKeyId = lib.mkOption {
            type = lib.types.str;
            description = "Secret ID of the S3 access key ID.";
          };
          secretAccessKey = lib.mkOption {
            type = lib.types.str;
            description = "Secret ID of the S3 secret access key.";
          };
          password = lib.mkOption {
            type = lib.types.str;
            description = "Secret ID of the restic repository password.";
          };
        };
      };

      config = lib.mkIf cfg.enable {
        systemd.services.restic-secrets = {
          description = "Fetch restic credentials from Bitwarden Secrets Manager";
          wants = [ "network-online.target" ];
          after = [ "network-online.target" ];
          environment = {
            ACCESS_KEY_ID_SECRET = cfg.secrets.accessKeyId;
            SECRET_ACCESS_KEY_SECRET = cfg.secrets.secretAccessKey;
            PASSWORD_SECRET = cfg.secrets.password;
            HOME = secretsDir;
          };
          serviceConfig = {
            Type = "oneshot";
            RemainAfterExit = true;
            ExecStart = lib.getExe fetchSecrets;
            LoadCredential = "bws-token:${cfg.bwsTokenFile}";
            RuntimeDirectory = baseNameOf secretsDir;
            RuntimeDirectoryMode = "0700";
          };
        };

        services.restic.backups.home = {
          inherit (cfg) repository;
          environmentFile = "${secretsDir}/env";
          passwordFile = "${secretsDir}/password";
          initialize = true;
          inhibitsSleep = true;
          createWrapper = true;
          paths = [ home ];
          exclude =
            map (p: "${home}/${p}") [
              ".cache"
              ".local/share/Trash"
              ".local/share/Steam"
              ".local/share/flatpak"
              ".local/share/containers"
              ".local/share/mise"
              ".local/state/direnv-layouts"
              ".local/state/sandboxes"
              ".local/share/NuGet"
              ".aspire"
              ".var/app/*/cache"
              ".npm"
              ".cargo/registry"
              ".cargo/git"
              ".nuget/packages"
              ".gradle/caches"
              ".m2/repository"
            ]
            ++ [
              "node_modules"
              ".venv"
              ".direnv"
            ];
          extraBackupArgs = [ "--exclude-caches" ];
          pruneOpts = [
            "--keep-daily 7"
            "--keep-weekly 4"
            "--keep-monthly 6"
          ];
          timerConfig = {
            OnCalendar = "daily";
            Persistent = true;
            RandomizedDelaySec = "1h";
          };
        };

        systemd.services.restic-backups-home = {
          requires = [ "restic-secrets.service" ];
          after = [ "restic-secrets.service" ];
          environment.AWS_DEFAULT_REGION = cfg.region;
        };
      };
    };
}
