# huawei-wmi: HONOR MagicBook series support — upstream patch series

Draft series for platform-driver-x86, split from the local DRB-P work into
upstream-reviewable patches.

## Series

| Patch | Subject | What it adds |
|---|---|---|
| 0001 | platform/x86: huawei-wmi: add touchpad and refresh rate keys | keymap: 0x283/0x2a3 (KEY_TOUCHPAD_ON/OFF), 0x2a7 (KEY_REFRESH_RATE_TOGGLE) |
| 0002 | platform/x86: huawei-wmi: add platform profile support | `platform_profile` via `\STUB` (0x0E04/0x0F04), Fn+P events 0x2a0/0x2a1/0x2a8 |
| 0003 | platform/x86: huawei-wmi: add keyboard backlight support | `platform::kbd_backlight` LED via `\GKBM`/`\SKBM`, EC-driven 0x2b1..0x2b4 and OS-driven 0x2b5 |

Base: `drivers/platform/x86/huawei-wmi.c` from mainline (fetched 2026-12-13).
The local/DRB-P-only attributes (`perf_mode`, `kbd_backlight`) are deliberately
not part of the series: upstream uses `platform_profile` and the LED class
instead.

## Before sending

1. Set your real identity (DCO requires it) and regenerate:

   ```sh
   ./prepare.sh "Ваше Имя" "you@example.com"
   ```

   The script re-authors the three commits, adds `Signed-off-by`, rebuilds
   `patches/` and fills in the cover letter.

2. Checkpatch (already clean for the draft):

   ```sh
   for p in patches/000[1-3]*.patch; do
       perl /lib/modules/$(uname -r)/build/scripts/checkpatch.pl --no-tree --strict "$p"
   done
   ```

   Expected: `0 errors, 0 warnings, 0 checks` for each patch.

3. Optional: build-check against your kernel headers:

   ```sh
   cp repo/drivers/platform/x86/huawei-wmi.c /tmp/huawei-wmi.c
   # obj-m := huawei-wmi.o, then: make -C /lib/modules/$(uname -r)/build M=/tmp LLVM=1 modules
   ```

4. If maintainers ask to rebase on `platform-driver-x86/for-next`, pull that
   branch and re-apply; only patch 0001/0003 touch code that Denis Yakovlev's
   in-flight series also changes.

## Recipients

```
To:  platform-driver-x86@vger.kernel.org
To:  linux-kernel@vger.kernel.org
Cc:  Hans de Goede <hansg@kernel.org>
Cc:  Ilpo Järvinen <ilpo.jarvinen@linux.intel.com>
Cc:  Ayman Bagabas <ayman.bagabas@gmail.com>
Cc:  Denis Yakovlev <mfthesun@vivaldi.net>
```

Denis is working on the MagicBook Pro 16 (DRA-XX) features; the cover letter
already says we are ready to rebase or drop the overlapping patches.

## Sending

Preferred (b4):

```sh
b4 prep --check                 # optional lint
b4 send --dry-run               # inspect the mails
b4 send
```

Or classic:

```sh
git send-email --to=platform-driver-x86@vger.kernel.org \
  --to=linux-kernel@vger.kernel.org \
  --cc="Hans de Goede <hansg@kernel.org>" \
  --cc="Ilpo Järvinen <ilpo.jarvinen@linux.intel.com>" \
  --cc="Ayman Bagabas <ayman.bagabas@gmail.com>" \
  --cc="Denis Yakovlev <mfthesun@vivaldi.net>" \
  patches/*.patch
```

Requires `git send-email` configured (SMTP); `b4` needs `b4 prep`/`b4 send`
configuration and a lore-friendly identity.

## After sending

- Watch the platform-driver-x86 list and reply to review within a few days.
- Keep the hardware available: reviewers often ask for dmesg, `acpidump`
  excerpts or behaviour on AC/battery.
- Expect at least one respin (v2) — that is normal.

## Tested hardware

HONOR MagicBook Pro DRB-P, board DRB-P-PCB, BIOS 3.04, CachyOS, kernel 7.3.8.
Fn+P switches profile (power-profiles-daemon follows), Fn+Space cycles
off/low/high with LED notifications, camera/touchpad/Fn+R reach userspace.
