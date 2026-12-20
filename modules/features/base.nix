{ self, ... }:
{
  # What every host gets. Anything optional stays a separate feature that
  # hosts import by name.
  flake.nixosModules.base = {
    imports = with self.nixosModules; [
      homeManager
      nixSettings
      boot
      locale
      networking
      users
      fonts
      audio
    ];
  };
}
