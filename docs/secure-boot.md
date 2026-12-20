# Secure Boot

The `secureBoot` feature uses lanzaboote to sign the bootloader and kernel
images. Keys are per machine, so each host is enrolled once, in this order:

1. Install and boot NixOS normally with Secure Boot off.
2. Create keys **before** the first switch with the feature enabled:
   `sudo nix run nixpkgs#sbctl -- create-keys`. lanzaboote signs while
   installing the bootloader, so without them the switch fails with "Failed to
   read public key from /var/lib/sbctl/keys/db/db.pem".
3. Import `secureBoot`, rebuild, and check `sudo sbctl verify`. Everything under
   `EFI/BOOT`, `EFI/Linux` and `EFI/systemd` must be signed. Kernels and initrds
   under `EFI/nixos` are expected to show as not signed. Reboot once with Secure
   Boot still off to prove the new bootloader works.
4. In the firmware, enter Setup Mode by erasing only the Platform Key. Do not
   pick "Clear All Secure Boot Keys": that also drops the revocation list.
5. `sudo sbctl enroll-keys --microsoft`. The flag keeps Microsoft's
   certificates, which sign Windows and discrete GPU option ROMs. Without them
   you can lose display output at power-on. On laptops, add
   `--firmware-builtin` to keep the vendor's own keys for firmware updates.
6. Reboot, enable Secure Boot, and confirm `sudo bootctl status` reports
   "Secure Boot: enabled (user)".
7. On a dual-boot machine, test that Windows still boots.
