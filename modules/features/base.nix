{ self, ... }:
{
  flake.nixosModules.base = {
    imports = with self.nixosModules; [
      homeManager
      nixSettings
      boot
      locale
      networking
      users
      shell
      fonts
      audio
    ];
  };
}
