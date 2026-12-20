# vidar: ASUS Zenbook S14 (UX5406AA)

## Intent

Get a basic, working NixOS install on a new laptop using this repo, plus steps
to follow on the machine. Core Ultra 9 386H (Panther Lake), 32 GB RAM,
2880x1800 120 Hz panel.

## Goals

- New host `vidar`, composed from existing features like hodur, plus zram,
  keyring and a new `zenbook` feature.
- README with the steps: BIOS update, partitioning, install, checks.
- Fix the repo warts listed under Cleanup, for all hosts.

## Non-goals

- Dual boot. The whole disk goes to NixOS.
- Hibernation (zram only, no swap partition).
- Secure Boot at install time. lanzaboote can follow once the machine works.

## Constraints

- Needs a kernel newer than the NixOS default (6.18). Owners report the GPU
  failing on 6.19 and working on 7.0.2, and audio broken on 7.1.5. Use
  `linuxPackages_latest` with an updated lock file (unstable has 7.3.9).
  Audio on 7.3.9 is expected, not confirmed.
- `xe.enable_dpcd_backlight=1` is needed for brightness control.
- The installer may need `nomodeset`. Wi-Fi in the installer is unconfirmed.
- The authoring machine has no Nix: the lock update and first evaluation
  happen on the laptop. flake.lock is shared with uller and hodur.
- The repo must live at `~/nixos` for the niri symlink.

## Approaches

1. **Full wipe, manual partitioning (chosen).** Simple, and matches how the
   other hosts were installed. Windows can be reinstalled if needed.
2. Keep Windows alongside. Keeps a fallback, but costs disk space and adds
   BitLocker and boot handling. There is nothing on the machine to preserve.

## Design

- Disk: 1 GB ESP, remainder LUKS2 with ext4 root.
- `modules/features/zenbook.nix`: latest kernel, redistributable firmware,
  backlight parameter.
- `modules/hosts/_vidar/`: staged so import-tree skips it until
  `_hardware.nix` is generated, then renamed to `vidar` during install.
- `config/niri/hosts/vidar.kdl`: eDP-1 at 2880x1800, 120 Hz, scale 2.

## Cleanup

- The niri config spawns `swaylock` and `brightnessctl`, but nothing in the
  repo installs either, and nothing locks the screen before suspend.
- The RTC-in-local-time setting is in the shared locale feature but only
  suits dual-boot hosts. Move it to its own feature.
- Every host repeats the same eight core imports. Group them as `base`.
- Stale docs: uller "not yet added", "both hosts" comments, and a pointer to
  a README that does not exist.

## Left to the builder

README wording, and the exact check commands.
