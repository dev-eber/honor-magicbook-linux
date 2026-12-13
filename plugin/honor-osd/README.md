# HONOR OSD

An on-screen display for HONOR MagicBook laptops, rendered by Caelestia's own
bar popout container (the same plate and animation as the taskbar popouts).

![Performance mode](screenshots/profile.png)

## What it shows

- **Performance mode** (Fn+P): Smart, Performance or Hunter, polled from the
  firmware through the patched `huawei-wmi` driver (`perf_mode` attribute or
  `platform_profile`, whichever the installed driver provides).
- **Keyboard backlight** (Fn+Space): off, low, high or auto.
- **Camera**, **touchpad** and **refresh-rate** keys, pushed in by the
  `honor-hotkeysd` helper over IPC.

![Keyboard backlight](screenshots/kbd.png)

## Requirements

1. A HONOR MagicBook laptop with a patched `huawei-wmi` driver exposing the
   extra keys and firmware modes (see the `honor-hotkeys` project; an upstream
   series for platform-driver-x86 is in progress).
2. For the camera, touchpad, refresh-rate and keyboard-backlight events: the
   `honor-hotkeysd` user service, which reads `/dev/input/eventN` and calls
   `caelestia shell honorOsd osd <kind> <value>`.
3. Caelestia 2.8 or newer.

The performance-mode OSD works on its own; the rest is driven by the helper.

## Enabling

Copy the folder to `~/.config/caelestia/plugins/honor-osd` and restart the
shell:

```sh
systemctl --user restart caelestia-shell
```

The plugin is enabled by default; it registers a hidden bar widget whose only
purpose is to give the shell a native popout to render.

## Core hook

Caelestia treats every open popout as a keyboard owner unless it is listed in
`isDockPopout`. Without the hook the OSD steals the keyboard for two seconds
and the previously focused window is dimmed by the `caelestia-opacity` KWin
rule. Add one line to `modules/bar/popouts/Wrapper.qml`:

```qml
readonly property bool isDockPopout: ... || currentName === "honor-osd" || currentIsContext
```

Details in `docs/core-hooks.md`. Re-apply after a shell update if it is
overwritten.

## Verification

- Press Fn+P: the popout shows the new mode and `powerprofilesctl` follows.
- Press Fn+Space: the backlight cycles and the popout shows the level.
- `caelestia shell honorOsd osd camera off` shows the camera plate manually.

## Known limitations

- Hunter is reported as Performance when the driver only exposes
  `platform_profile` (power-profiles-daemon has no separate Hunter profile).
- The camera state is derived from the key press, not read back from the EC.
- The refresh-rate toggle switches between the lowest and the highest rate of
  the current resolution.

## License

MIT
