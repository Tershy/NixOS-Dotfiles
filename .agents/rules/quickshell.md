---
trigger: glob
globs: "*.qml"
description: "Quickshell 0.3.0 / QML conventions for this repo: structure, singletons, scaling, colors, hit areas, popups, IPC, persistent state."
---

# Quickshell / QML rules

Docs: https://quickshell.org/docs/v0.3.0 only.

## Structure
- `shell.qml` is the entry point: a `ShellRoot` instantiating `Bar`, `AppLauncher`, `WallpaperPicker` and `PopupHost`, plus the `IpcHandler`s.
- `//@ pragma UseQApplication` must stay the first line of `shell.qml`. System tray right-click menus need it.
- Components import by directory: `qs.config`, `qs.modules.bar`, `qs.modules.popup`, … Quickshell generates `qmldir` from capitalised `.qml` files, so never write a `qmldir` by hand.
- Imports are per file. A child component needs its own imports even if its parent has them.
- `Quickshell.Io` (`FileView`, `Process`, `IpcHandler`) is imported separately from `Quickshell`.

## Singletons
- Use `pragma Singleton` + `Singleton {}` from Quickshell, not `QtObject`. This is the pattern that reloads correctly.
- Existing singletons: `Colors` (`config/Colors.qml`, which also owns `scale`), `AppLauncherState`, `WallpaperState`.

## Look and size
- Size everything through the user scale: `Math.round(N * Colors.scale)`. New components must follow this, because the scale popup depends on it.
- Use only `Colors.*` roles (`barBg`, `base`, `surface0`, `text`, `subtext0`, `sky`, …). Never hardcode hex values or reference Material You token names in components; `Colors.qml` is the facade.
- Text uses `"Maple Mono NF"`, as in `Clock.qml`.

## Hit areas (known bug)
- Using `Pill` as a root or wrapper has produced collapsed, dead hit areas.
- Clickable things are a plain `Rectangle`/`Item` with explicit `implicitWidth`/`implicitHeight` and a `MouseArea { anchors.fill: parent }`.
- `Bar.qml` still wraps the clock (`clockPill`) and the power button (`powerPill`) in `Pill`. Migrate a wrapper before adding click behaviour to what it wraps.

## Popups and overlays
- Toasts and notifications go through the shared system in `modules/popup/` (`PopupCard` + `PopupHost`, with slide/ease animation). Don't build a second one.
- Bar-attached popups follow the `PowerMenu` / `ScalePopup` pattern: declared in `Bar.qml` and toggled through a `shown` property.

## IPC and testing
- New IPC targets go in `shell.qml` as `IpcHandler`s. Test them with `qs ipc call <target> <function>`.
- Test notifications with `notify-send` (libnotify is installed system-wide).
- If you're unsure how to read Quickshell's logs or errors in 0.3.0, check `qs --help` rather than guessing.

## Persistent state
- Store state under `Quickshell.statePath(...)`, either as `Settings` (see the scale handling in `Colors.qml`) or as a JSON file via `FileView`.
- Never write inside the config directory: it is HM-managed and read-only.

## Animations
- Use shared durations and easing curves instead of per-file magic numbers. Once a shared animation singleton exists in `config/`, every animation uses it.
