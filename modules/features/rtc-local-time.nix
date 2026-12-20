{ ... }:
{
  # For hosts that dual-boot Windows, which writes local time to the RTC.
  # Without this the clocks disagree by the UTC offset after each switch.
  # Leave it off elsewhere: NixOS keeps the RTC in UTC by default.
  flake.nixosModules.rtcLocalTime = {
    time.hardwareClockInLocalTime = true;
  };
}
