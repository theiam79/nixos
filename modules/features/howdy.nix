{ ... }:
{
  flake.nixosModules.howdy = {
    services.howdy = {
      enable = true;
      control = "sufficient";
    };

    security.pam.howdy.enable = false;
    security.pam.services.swaylock.howdy.enable = true;
  };
}
