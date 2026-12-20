{ inputs, ... }:
{
  flake.nixosModules.dotnet =
    { pkgs, lib, ... }:
    let
      dotnetSdk =
        with pkgs.dotnetCorePackages;
        combinePackages [
          sdk_11_0
          sdk_10_0_4xx
          sdk_10_0_1xx
        ];
    in
    {
      environment.systemPackages = [
        dotnetSdk
        inputs.aspire.packages.${pkgs.stdenv.hostPlatform.system}.aspire-cli
        pkgs.nodejs
        pkgs.nssTools
        pkgs.openssl
        pkgs.powershell
      ];

      environment.sessionVariables = {
        ASPIRE_CONTAINER_RUNTIME = "podman";
        DOTNET_CLI_TELEMETRY_OPTOUT = "1";
        DOTNET_ROOT = "${dotnetSdk}/share/dotnet";
        NPM_CONFIG_PREFIX = "$HOME/.local/share/npm";
        PLAYWRIGHT_MCP_BROWSER = "chromium";
        PLAYWRIGHT_MCP_EXECUTABLE_PATH = lib.getExe pkgs.chromium;
        PLAYWRIGHT_SKIP_VALIDATE_HOST_REQUIREMENTS = "true";
        SSL_CERT_DIR = "$HOME/.aspnet/dev-certs/trust:/etc/ssl/certs";
        SSL_CERT_FILE = "/etc/ssl/certs/ca-certificates.crt";
      };

      environment.extraInit = ''
        export PATH="$HOME/.local/share/npm/bin:$PATH"
      '';

      systemd.user.services.nssdb = {
        description = "Create the NSS database that holds trusted development certificates";
        wantedBy = [ "default.target" ];
        unitConfig.ConditionPathExists = "!%h/.pki/nssdb/cert9.db";
        serviceConfig.Type = "oneshot";
        script = ''
          mkdir -p "$HOME/.pki/nssdb"
          ${pkgs.nssTools}/bin/certutil -N -d "sql:$HOME/.pki/nssdb" --empty-password
        '';
      };

      programs.nix-ld.libraries = with pkgs; [
        alsa-lib
        at-spi2-core
        cairo
        cups
        dbus
        expat
        fontconfig
        freetype
        glib
        libdrm
        libgbm
        libGL
        libxkbcommon
        nspr
        nss
        pango
        systemd
        libx11
        libxcb
        libxcomposite
        libxdamage
        libxext
        libxfixes
        libxrandr
      ];
    };
}
