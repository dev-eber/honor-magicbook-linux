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

The DKMS-built module is **not signed**. With Secure Boot enabled it will be
rejected by the kernel unless you sign it with a key enrolled in MOK (or db),
for example:

```sh
openssl req -new -x509 -newkey rsa:2048 -nodes -days 36500 \
  -keyout /var/lib/huawei-wmi/mok.key -out /var/lib/huawei-wmi/mok.crt \
  -subj "/CN=huawei-wmi DKMS/" -addext keyUsage=digitalSignature \
  -addext extendedKeyUsage=codeSigning
mokutil --import /var/lib/huawei-wmi/mok.crt
# after reboot + Enroll MOK, sign every rebuilt module:
/usr/lib/modules/$(uname -r)/build/scripts/sign-file sha512 \
  /var/lib/huawei-wmi/mok.key /var/lib/huawei-wmi/mok.crt \
  /usr/lib/modules/$(uname -r)/updates/dkms/huawei-wmi.ko
```

Otherwise keep Secure Boot disabled.

## Conflicts

This package owns the `huawei-wmi` module. Do not combine it with the manual
out-of-tree build from `honor-hotkeys` (`/lib/modules/*/updates/huawei-wmi.ko`)
— remove one of them first. It also overrides the in-tree module; that is
intended.

## Upstream

The same features are prepared as a kernel patch series for
platform-driver-x86. When they land, this package can be dropped.
