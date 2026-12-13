# huawei-wmi-honor-magicbook-dkms

DKMS package with a patched `huawei-wmi` driver for HONOR MagicBook laptops
(MagicBook Pro 14/16, X14/X16 Plus, Pro DRB-P tested).

## What it adds

- **Platform profile** (`/sys/firmware/acpi/platform_profile`): `\STUB` based
  get/set plus notifications for the Fn+P EC events, so
  `power-profiles-daemon` and the desktop see smart/performance immediately.
- **Keyboard backlight** as `platform::kbd_backlight` LED: `\GKBM`/`\SKBM`
  get/set, both EC-driven (`0x2b1..0x2b4`) and OS-driven (`0x2b5`) models.
  The DRB-P needs the second style, otherwise Fn+Space does nothing.
- **Extra keys**: touchpad on/off (`0x283`/`0x2a3`), refresh rate toggle
  (`0x2a7`), camera (`0x288`, already upstream).

All features are detected at runtime (`\STUB`, `\GKBM` read, event codes), so
other models are unaffected.

## Install

```sh
makepkg -si
```

Requirements:

- headers for every kernel you boot: `linux-cachyos-headers` (CachyOS) or
  `linux-headers` (Arch);
- `clang` and `lld` are dependencies, because CachyOS kernels are built with
  clang; the build script picks clang or gcc automatically from
  `include/config/auto.conf`.

Verify after install:

```sh
cat /sys/firmware/acpi/platform_profile
cat /sys/class/leds/platform::kbd_backlight/brightness
powerprofilesctl
```

## Secure Boot

DKMS signs the module with a generated MOK key on every build. That is not
enough by itself: the kernel trusts module signatures only through the
`machine` keyring, which needs MOK enrollment plus `mokutil --trust-mok-list`,
and MOK Manager comes from shim. sbctl/db keys are not used for module
verification.

Check and enroll (shim systems):

```sh
sudo pacman -S mokutil
sudo huawei-wmi-secureboot            # status
sudo huawei-wmi-secureboot --enroll
```

Full explanation, including why CachyOS's default sbctl setup cannot load
out-of-tree modules under Secure Boot, is in the repository's
`docs/secureboot.md`.

## Conflicts

This package owns the `huawei-wmi` module. Do not combine it with the manual
out-of-tree build from `honor-hotkeys` (`/lib/modules/*/updates/huawei-wmi.ko`)
— remove one of them first. It also overrides the in-tree module; that is
intended.

## Upstream

The same features are prepared as a kernel patch series for
platform-driver-x86. When they land, this package can be dropped.
