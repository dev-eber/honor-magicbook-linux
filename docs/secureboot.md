# Secure Boot and this driver

## The module is already signed

DKMS signs every module it builds, using a MOK key it generates on the first
build:

```
Signing key:        /var/lib/dkms/mok.key
Public certificate: /var/lib/dkms/mok.pub
modinfo -F signer huawei_wmi   # DKMS module signing key
```

That signature is necessary but **not sufficient**.

## Why signing alone does not help

The kernel verifies module signatures against the `secondary` keyring. MOK keys
reach it only through the `machine` keyring, and only when the firmware
variable `MokListTrustedRT` exists. Without it, MOK certificates are routed to
the `platform` keyring, which the kernel uses for EFI binaries, not modules.

Keys enrolled with `sbctl` go to the UEFI `db`, which lands in `platform` only.
There is no code path from `db` to `machine`, so **a module signed with the
sbctl/db key is not trusted under `lockdown=integrity`**.

This is a kernel design point, not a packaging problem; it is the same reason
CachyOS issue [#743](https://github.com/CachyOS/linux-cachyos/issues/743) was
opened (and closed without a config fix).

## What actually works

### 1. Secure Boot off (default)

Everything works. Nothing to do.

### 2. shim + MOK (works on shim-based boot chains)

```sh
sudo pacman -S mokutil
sudo huawei-wmi-secureboot            # status
sudo huawei-wmi-secureboot --enroll   # import cert + trust-mok-list
```

Reboot and confirm **both** `Enroll MOK` and `Trust MOK list` in MOK Manager
(part of shim). Then reboot again and verify:

```sh
keyctl show %:.machine                 # DKMS key should be there
modinfo -F signer huawei_wmi           # DKMS module signing key
```

### 3. Boot chain without shim (CachyOS GRUB with `--disable-shim-lock`)

MOK Manager is unavailable, so MOK enrollment cannot be completed and DKMS
modules cannot be trusted under Secure Boot. Options:

- keep Secure Boot disabled (recommended for now);
- build the driver **into the kernel** (in-tree), so it is signed with the
  kernel build key — the upstream series in `patches/` is the way there;
- switch the boot chain to shim and use option 2.

There is no supported way to make an out-of-tree module load with Secure Boot
on CachyOS's default sbctl setup.
