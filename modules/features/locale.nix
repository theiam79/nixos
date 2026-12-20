{ ... }:
{
  flake.nixosModules.locale = {
    time.timeZone = "America/Chicago";
  };
}
