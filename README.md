# HONOR MagicBook on Linux

Driver patches, a hotkey helper and a Caelestia OSD plugin for HONOR MagicBook
laptops (tested on MagicBook Pro DRB-P).

The in-tree `huawei-wmi` driver does not handle several keys and firmware
features these laptops expose through the Huawei/HONOR WMI interface. This
repository collects the work to make them function, plus the packaging needed
to install it.

## Contents

| Path | What |
|---|---|
| [`dkms/`](dkms) | DKMS pacman package: patched `huawei-wmi` for Arch/CachyOS |
| [`patches/`](patches) | Upstream-ready kernel series for platform-driver-x86 (3 patches + cover letter) |
| [`plugin/honor-osd/`](plugin/honor-osd) | Caelestia (Quickshell) OSD plugin: performance mode, keyboard backlight, camera, touchpad, refresh rate |
| [`docs/`](docs) | screenshots |

## What gets fixed

- **Performance mode (Fn+P)**: `platform_profile` through `\STUB`; smart,
  performance and hunter modes, with notifications so power-profiles-daemon
  follows immediately.
- **Keyboard backlight (Fn+Space)**: `platform::kbd_backlight` LED through
  `\GKBM`/`\SKBM`. Handles models where the EC cycles the mode itself
  (`0x2b1..0x2b4`) and models where it leaves the switch to the OS
  (`0x2b5`, DRB-P).
- **Touchpad toggle (Fn+F3)**: `0x283`/`0x2a3` → `KEY_TOUCHPAD_ON/OFF`.
- **Refresh rate toggle (Fn+R)**: `0x2a7` →
  `KEY_REFRESH_RATE_TOGGLE`.
- Camera key `0x288` is already in mainline.

All features are detected at runtime (`\STUB`, a successful `\GKBM` read,
specific event codes), so other models are unaffected.

## Install (Arch / CachyOS)

### Pacman repository (recommended)

The repository is published to GitHub Pages and updated by CI on every push:

```ini
# /etc/pacman.conf
[honor-magicbook]
SigLevel = Optional TrustAll
Server = https://dev-eber.github.io/honor-magicbook-linux/$arch
```

```sh
sudo pacman -Sy
sudo pacman -S honor-magicbook/huawei-wmi-honor-magicbook-dkms
```

`TrustAll` is required because the package database is not signed; HTTPS is the
only transport protection. Updates come with the normal `pacman -Syu`.



### From a release package

Download `huawei-wmi-honor-magicbook-dkms-*.pkg.tar.zst` from the
[Releases](https://github.com/dev-eber/honor-magicbook-linux/releases) page and:

```sh
sudo pacman -U huawei-wmi-honor-magicbook-dkms-1.0.0-1-x86_64.pkg.tar.zst
```

You need the headers for every kernel you boot (`linux-cachyos-headers`,
`linux-headers`, ...). `clang` and `lld` are installed as dependencies because
CachyOS kernels are clang-built; `build.sh` picks clang or gcc automatically.

### From source

```sh
git clone https://github.com/dev-eber/honor-magicbook-linux
cd honor-magicbook-linux/dkms
makepkg -si
```

### AUR

An AUR package (`huawei-wmi-honor-magicbook-dkms`) is prepared and will be
pushed when new account registration reopens.

## Verify

```sh
cat /sys/firmware/acpi/platform_profile          # balanced / performance
powerprofilesctl                                  # follows Fn+P
cat /sys/class/leds/platform::kbd_backlight/brightness   # 0..2, Fn+Space
```

## Secure Boot

DKMS signs the module automatically with a generated MOK key
(`/var/lib/dkms/mok.pub`). Signing alone is **not** enough: under
`lockdown=integrity` the kernel only trusts keys in the `machine` keyring,
which requires MOK enrollment **and** `mokutil --trust-mok-list` (and shim for
MOK Manager). Keys enrolled with sbctl into the UEFI `db` are not used for
modules, so CachyOS's default sbctl-based Secure Boot cannot load out-of-tree
modules.

Check the state and enroll where possible:

```sh
sudo pacman -S mokutil
sudo huawei-wmi-secureboot            # status
sudo huawei-wmi-secureboot --enroll   # shim-based systems only
```

Read [docs/secureboot.md](docs/secureboot.md) for the full picture and the
available options (keep Secure Boot off, switch to shim, or build the driver
in-tree via the upstream series).

Do not install this package and a manual out-of-tree build at the same time —
both own the `huawei-wmi` module.

## Upstream status

The same features are prepared as a kernel series for platform-driver-x86
(`patches/`, checkpatch clean). Once merged, the DKMS package can be dropped.
The series overlaps with Denis Yakovlev's MagicBook Pro 16 work on the touchpad
and backlight patches; the cover letter says we are ready to rebase or drop the
duplicates.

## Caelestia plugin

`plugin/honor-osd` is an OSD rendered through the shell's native bar popout.
Copy it to `~/.config/caelestia/plugins/honor-osd`, restart the shell and apply
the one-line core hook. Ready patch: `plugin/honor-osd/docs/core-hook.patch`
(also at `patches/caelestia-core-honor-osd.patch`, against
`caelestia-kde/caelestia` 2.8.0).

```sh
# from a caelestia-kde/caelestia checkout
git apply patches/caelestia-core-honor-osd.patch
# or to an installed configuration
patch -p2 -d ~/.config/quickshell/caelestia < plugin/honor-osd/docs/core-hook.patch
```

Without it the OSD still appears, but for its two seconds it takes the
keyboard, the active window is dimmed by the `caelestia-opacity` KWin rule, and
the popout is closed while a fullscreen window is focused. The plugin includes
52 languages, screenshots and a store-ready manifest (schema validated).

## License

- kernel driver and patches: GPL-2.0-only;
- Caelestia plugin: MIT (see `plugin/honor-osd/LICENSE`).
