# vidar

ASUS Zenbook S14 UX5406AA: Core Ultra 9 386H (Panther Lake), 32 GB RAM,
2880x1800 120 Hz OLED. NixOS only, LUKS-encrypted root, zram, no hibernation.

## Why the `zenbook` feature

- **Latest kernel:** the NixOS default (6.18) is too old. Owners report the
  GPU [failing on 6.19 and working on 7.0](https://bbs.archlinux.org/viewtopic.php?id=313162),
  and [no internal audio on 7.1](https://github.com/thesofproject/linux/issues/5857).
  Drop it once the default is 7.2 or newer.
- **`xe.enable_dpcd_backlight=1`:** brightness control does nothing without it.

## Install

**This erases the whole disk.**

### 1. Prepare

- Update the BIOS from Windows (MyASUS or ASUS's support page).
- Check the branch is on GitHub. This must print a line:
  `git ls-remote --heads https://github.com/theiam79/nixos.git feat/vidar-zenbook-s14`
- Write the NixOS **minimal** ISO, x86_64, to a USB stick.
- In the BIOS setup (F2 at power-on), disable Secure Boot. The NixOS ISO is
  not signed for it. Esc at power-on normally opens the boot menu.

### 2. Boot and get online

In the NixOS boot menu choose **Options**, then **No modesetting**, then the
installer entry. The installer's kernel may be too old for this GPU and can
hang otherwise. The installed system does not need this.

```bash
sudo -i
setfont ter-v32n     # optional, bigger text
nmtui                # join Wi-Fi
ping -c3 nixos.org
```

If no Wi-Fi device shows up, use USB Ethernet or USB tethering from a phone.

### 3. Partition, encrypt, mount

Find the internal disk and check its size and model before going further:

```bash
lsblk -o NAME,SIZE,MODEL,TYPE
DISK=/dev/nvme0n1    # change if lsblk says otherwise
```

Everything on `$DISK` is lost from here:

```bash
wipefs -a "$DISK"
parted -s "$DISK" -- mklabel gpt \
  mkpart ESP fat32 1MiB 1GiB set 1 esp on \
  mkpart root 1GiB 100%
udevadm settle

cryptsetup luksFormat --type luks2 "${DISK}p2"   # choose the disk passphrase
cryptsetup open "${DISK}p2" cryptroot

mkfs.fat -F32 -n BOOT "${DISK}p1"
mkfs.ext4 -L nixos /dev/mapper/cryptroot

mount /dev/mapper/cryptroot /mnt
mkdir -p /mnt/boot
mount -o umask=0077 "${DISK}p1" /mnt/boot
```

### 4. Add the generated hardware config

```bash
export NIX_CONFIG="experimental-features = nix-command flakes"
nixos-generate-config --root /mnt

mkdir -p /mnt/home/tyler
git clone -b feat/vidar-zenbook-s14 https://github.com/theiam79/nixos.git \
  /mnt/home/tyler/nixos
cd /mnt/home/tyler/nixos

git mv modules/hosts/_vidar modules/hosts/vidar
cp /mnt/etc/nixos/hardware-configuration.nix modules/hosts/vidar/_hardware.nix
git add -A                     # flakes only see files git knows about
```

### 5. Check before installing

```bash
# Must print a cryptroot line. Without it the machine cannot boot.
grep luks modules/hosts/vidar/_hardware.nix

# Must match what is in configuration.nix and home.nix here. If it differs,
# change both files to this value.
grep stateVersion /mnt/etc/nixos/configuration.nix

# Must be 7.2 or newer.
nix eval --raw .#nixosConfigurations.vidar.config.boot.kernelPackages.kernel.version
```

### 6. Install

```bash
nixos-install --flake .#vidar                     # asks for a root password
nixos-enter --root /mnt -c 'passwd tyler'
nixos-enter --root /mnt -c 'chown -R tyler:users /home/tyler'
reboot
```

Remove the USB stick, enter the disk passphrase, then log in as `tyler`.

## First boot

The Wi-Fi network from the installer is not carried over: press Super+Return
for a terminal and run `nmtui` to join it again. Then check:

| Check | Good result |
|---|---|
| `uname -r` | 7.2 or newer |
| `niri msg outputs` | eDP-1 at 2880x1800, about 120 Hz |
| `wpctl status` | a real speaker under Sinks, not only "Dummy Output" |
| Brightness keys | panel dims and brightens |
| `nmcli device`, `bluetoothctl show` | Wi-Fi connected, controller present |
| Super+Alt+L | locks, and your password unlocks it |
| `nix shell nixpkgs#v4l-utils -c v4l2-ctl --list-devices` | the webcam is listed |
| `systemctl suspend` | wakes up locked, with Wi-Fi back |

Audio on this model was fixed upstream only recently. If it is missing, start
with `journalctl -k -b | grep -iE 'sof|soundwire|cs42l43|cs35l56'` and
https://github.com/thesofproject/linux/issues/5857.

If the brightness keys do nothing, look at `journalctl -k -b | grep -i backlight`
and try `xe.enable_dpcd_backlight=3` in `modules/features/zenbook.nix`.

Then commit and push the hardware config, so it is not only on this disk.
Pushing needs a GitHub login: run `gh auth login`, choose HTTPS, and answer No
to authenticating Git, because home-manager already sets that up:

```bash
cd ~/nixos
git add -A && git commit -m "feat: activate vidar"
git push
```

## Later

- hodur and uller share this `flake.lock`. Build each one and read its
  `nvd diff` before switching, because their next rebuild updates everything.
- Secure Boot: follow `docs/secure-boot.md`.
