# Caelestia core hooks for honor-osd

The plugin itself is self-contained: it declares a bar widget with a popout and
opens it through `Visibilities.activeBar().popouts`. One small local patch to the
shell is needed so the OSD does not steal the keyboard from the focused window.

## `modules/bar/popouts/Wrapper.qml`

`Panels.wantsKeyboard` treats every open popout as a keyboard owner unless it is
a "dock popout" (`isDockPopout`). When the OSD popout takes the keyboard, KWin
marks the previously focused window inactive, and Caelestia's own KWin rule
`caelestia-opacity` (`opacityinactive=95`) makes that window 95 % opaque — the
visible "window became translucent" effect.

Add the OSD to the transient list:

```qml
readonly property bool isDockPopout: currentName === "dockhover" || currentName === "greeter"
    || currentName === "activewindow" || currentName === "appmenu" || currentName === "github"
    || currentName === "honor-osd" || currentIsContext
```

With that the bar window keeps `WlrKeyboardFocus.None` while the OSD is open,
the application stays active and fully opaque, and the plate still slides in
through the normal popout container.

Re-apply this one line after a Caelestia update if it is overwritten.
