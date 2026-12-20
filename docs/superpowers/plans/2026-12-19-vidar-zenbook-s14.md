# vidar (Zenbook S14) Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Tidy the shared modules, add a `vidar` host for the ASUS Zenbook S14 UX5406AA, and document its install.

**Architecture:** Shared fixes land first so vidar builds on them. The host is staged as `_vidar` (skipped by import-tree) and renamed on the laptop once `_hardware.nix` exists.

**Tech Stack:** NixOS unstable, flake-parts, import-tree, home-manager, niri.

**Spec:** `docs/superpowers/specs/2026-12-19-vidar-zenbook-s14-design.md`

## Global Constraints

- Kernel on vidar: `linuxPackages_latest`, from a lock that provides at least 7.2.
- Kernel parameter on vidar: `xe.enable_dpcd_backlight=1`.
- Whole disk: 1 GB ESP, remainder LUKS2 with ext4 root. No swap partition.
- No `secureBoot`, `windowsBoot` or `rebootToWindows` on vidar.
- On hodur and uller, the only behaviour change is working lock and brightness keys and locking before suspend.
- Nothing is called verified until it has been evaluated with Nix.

## Review Focus

- Stale lock gives kernel 7.1 and no audio: the README prints the kernel version before installing.
- `_hardware.nix` missing the LUKS device, so it cannot boot: the README checks for it before installing.
- New files not in git are invisible to the flake: the README runs `git add` before evaluating.
- `tyler` has no password or does not own the home directory: the README sets both before rebooting.
- Wrong disk wiped: the README identifies the disk first and uses a `DISK` variable.

---

### Task 1: Shared cleanup

**Files:**
- Create: `modules/features/base.nix`, `modules/features/rtc-local-time.nix`
- Modify: `modules/features/{niri,locale,audio,users}.nix`, `modules/hosts/{hodur,uller}/configuration.nix`, `CLAUDE.md`

**Interfaces:**
- Produces: `flake.nixosModules.base` (imports `homeManager nixSettings boot locale networking users fonts audio`), `flake.nixosModules.rtcLocalTime`

- [ ] **Step 1:** Move `time.hardwareClockInLocalTime = true` from `locale.nix` to `rtcLocalTime`. Import it on hodur and uller.
- [ ] **Step 2:** Add `base` and replace the eight repeated imports on both hosts.
- [ ] **Step 3:** In `niri.nix`, add `brightnessctl` to the system packages and `security.pam.services.swaylock = { }`. On the home side, enable `programs.swaylock` and a `services.swayidle` `before-sleep` event that runs `swaylock -f`.
- [ ] **Step 4:** Fix the stale comments and the uller entry in `CLAUDE.md`, and document `base`.
- [ ] **Step 5:** Evaluate `.#nixosConfigurations.{hodur,uller}.config.system.build.toplevel.drvPath`. Expected: a store path for each. Without Nix, report as unevaluated.
- [ ] **Step 6:** Commit.

### Task 2: zenbook feature and vidar host

**Files:**
- Create: `modules/features/zenbook.nix`, `modules/hosts/_vidar/{default,configuration,home}.nix`, `config/niri/hosts/vidar.kdl`
- Modify: `CLAUDE.md` (Hosts section)

**Interfaces:**
- Consumes: `base` from Task 1
- Produces: `flake.nixosModules.{zenbook,vidar}`, `flake.homeModules.vidar`, `flake.nixosConfigurations.vidar`

- [ ] **Step 1:** `zenbook.nix` sets `boot.kernelPackages = pkgs.linuxPackages_latest`, `boot.kernelParams = [ "xe.enable_dpcd_backlight=1" ]` and `hardware.enableRedistributableFirmware = true`.
- [ ] **Step 2:** `default.nix` mirrors hodur's. `configuration.nix` imports `./_hardware.nix base zram niri firefox battery keyring zenbook`, with hostname `vidar` and `system.stateVersion = "26.11"`.
- [ ] **Step 3:** `home.nix` imports `shell git packages niri noctalia`, with username `tyler`, home `/home/tyler` and stateVersion `26.11`.
- [ ] **Step 4:** `vidar.kdl` sets `output "eDP-1"` to `scale 2`, with no `mode` line, since a guessed refresh rate would not match. The README checks for 120 Hz.
- [ ] **Step 5:** With Nix available, in a scratch copy: rename `_vidar` to `vidar`, add a dummy `_hardware.nix` with a LUKS root and ESP, update `nixpkgs` and `home-manager`, and evaluate all three hosts. Expected: three store paths, and kernel at least 7.2 on vidar. Otherwise report as unevaluated.
- [ ] **Step 6:** Commit.

### Task 3: Install README

**Files:**
- Create: `modules/hosts/_vidar/README.md`

**Interfaces:**
- Consumes: the `_vidar` directory and flake output `vidar` from Task 2

- [ ] **Step 1:** Preparation: update the BIOS from Windows, write the NixOS minimal ISO to USB, disable Secure Boot.
- [ ] **Step 2:** Boot and network: add `nomodeset` at the boot menu, use `nmtui`, fall back to USB Ethernet or phone tethering.
- [ ] **Step 3:** Disk: identify with `lsblk`, set `DISK`, then partition, `luksFormat`, format and mount (`/boot` with `umask=0077`).
- [ ] **Step 4:** Config: generate the hardware config, clone to `/mnt/home/tyler/nixos` and check out the branch, rename `_vidar` to `vidar`, copy in `_hardware.nix`, match both `stateVersion` values to the generated one, `git add`, update `nixpkgs` and `home-manager` in the lock.
- [ ] **Step 5:** Checks before installing: `boot.initrd.luks.devices` is present in `_hardware.nix`; `nix eval --raw .#nixosConfigurations.vidar.config.boot.kernelPackages.kernel.version` prints at least 7.2.
- [ ] **Step 6:** Install: `nixos-install --flake .#vidar`, set tyler's password with `nixos-enter`, `chown -R 1000:100 /mnt/home/tyler`, reboot.
- [ ] **Step 7:** First-boot checks: `uname -r`, `niri msg outputs` (120 Hz), `wpctl status` (a real sink, not Dummy Output), brightness keys, Wi-Fi, Bluetooth, webcam, lock on suspend and resume. Then commit `_hardware.nix` and the lock.
- [ ] **Step 8:** Note that the lock is shared: build hodur and uller against it before switching either. Commit.
