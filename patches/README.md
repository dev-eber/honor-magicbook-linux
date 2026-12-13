# Upstream kernel series (draft)

Three patches for `platform-driver-x86`, split from the work in this
repository:

| Patch | Subject | What it adds |
|---|---|---|
| 0001 | add touchpad and refresh rate keys | keymap: 0x283/0x2a3 (KEY_TOUCHPAD_ON/OFF), 0x2a7 (KEY_REFRESH_RATE_TOGGLE) |
| 0002 | add platform profile support | `platform_profile` via `\STUB` (0x0E04/0x0F04), Fn+P events 0x2a0/0x2a1/0x2a8 |
| 0003 | add keyboard backlight support | `platform::kbd_backlight` LED via `\GKBM`/`\SKBM`, EC-driven 0x2b1..0x2b4 and OS-driven 0x2b5 |

Base: `drivers/platform/x86/huawei-wmi.c` from mainline (December 2026);
`huawei-wmi-upstream.c` is that file with all three patches applied.

## Status

Draft. The author and `Signed-off-by` lines are placeholders
(`Your Name <you@example.com>`) — re-author them with a real name and email
before sending, as the DCO requires.

Checkpatch passes:

```sh
for p in 000[1-3]*.patch; do
    perl /usr/lib/modules/$(uname -r)/build/scripts/checkpatch.pl \
        --no-tree --strict "$p"
done
# 0 errors, 0 warnings, 0 checks
```

## Sending

```sh
git am 000*.patch
# re-author and sign off each commit with your identity:
git rebase --exec 'git commit --amend --no-edit --reset-author -s' HEAD~3
# then regenerate and send
git format-patch -3 --cover-letter -o out
b4 send --dry-run out/*.patch    # or git send-email
```

Recipients:

```
To:  platform-driver-x86@vger.kernel.org
To:  linux-kernel@vger.kernel.org
Cc:  Hans de Goede <hansg@kernel.org>
Cc:  Ilpo Järvinen <ilpo.jarvinen@linux.intel.com>
Cc:  Ayman Bagabas <ayman.bagabas@gmail.com>
Cc:  Denis Yakovlev <mfthesun@vivaldi.net>
```

The cover letter notes the overlap with Denis Yakovlev's MagicBook Pro 16
series (touchpad and backlight) and offers to rebase or drop the duplicates.

## Tested hardware

HONOR MagicBook Pro DRB-P, board DRB-P-PCB, BIOS 3.04, CachyOS, kernel 7.3.8.
Fn+P switches the profile (power-profiles-daemon follows), Fn+Space cycles
off/low/high with LED notifications, camera/touchpad/Fn+R reach userspace.
