{ ... }:
{
  flake.nixosModules.rtcLocalTime = {
    time.hardwareClockInLocalTime = true;
  };
}
