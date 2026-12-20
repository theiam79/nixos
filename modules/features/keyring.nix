{ ... }:
{
  flake.nixosModules.keyring = { pkgs, ... }: {
    services.gnome.gnome-keyring.enable = true;

    security.pam.services.login.enableGnomeKeyring = true;

    environment.systemPackages = with pkgs; [
      gcr_4
      libsecret
    ];
  };
}
