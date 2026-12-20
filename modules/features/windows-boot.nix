{ ... }:
{
  flake.nixosModules.windowsBoot =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      cfg = config.custom.windowsBoot;
    in
    {
      options.custom.windowsBoot = {
        enable = lib.mkEnableOption "mirroring the Windows bootloader into the NixOS ESP";

        efiUuid = lib.mkOption {
          type = lib.types.str;
          description = "UUID of the Windows EFI System Partition.";
          example = "92D5-3AA7";
        };

        mountPoint = lib.mkOption {
          type = lib.types.str;
          default = "/boot/efi/windows";
          description = "Where the Windows ESP is mounted.";
        };
      };

      config = lib.mkIf cfg.enable {
        fileSystems.${cfg.mountPoint} = {
          device = "/dev/disk/by-uuid/${cfg.efiUuid}";
          fsType = "vfat";
          options = [
            "nofail"
            "umask=0077"
          ];
        };

        system.activationScripts.syncWindowsBootloader = ''
          if [ -d ${lib.escapeShellArg cfg.mountPoint}/EFI/Microsoft ]; then
            ${pkgs.rsync}/bin/rsync -a --delete \
              ${lib.escapeShellArg cfg.mountPoint}/EFI/Microsoft \
              ${config.boot.loader.efi.efiSysMountPoint}/EFI/
          else
            echo "windows-boot: ${cfg.mountPoint}/EFI/Microsoft not found, skipping bootloader sync" >&2
          fi
        '';
      };
    };
}
