---
trigger: model_decision
description: "Read before touching theming, colours, wallpapers, matugen config/templates, kitty colours, or the Hyprland Lua config (binds, decorations, colour loading)."
---

# Theming (matugen) and Hyprland Lua rules

## Pipeline
`WallpaperState.qml`'s `setWallpaper()` runs two `Process` calls:
1. `awww img <path>`
2. `matugen image <path> -t scheme-vibrant --source-color-index 0`

`--source-color-index 0` is mandatory: a headless `Process` has no TTY, so matugen's interactive colour prompt would block.

## Outputs and reloads
All outputs are runtime files and must never be HM-managed or committed.

| App | Output | Reload |
|---|---|---|
| kitty | `~/.config/kitty/current-theme.conf` | `post_hook` loops live `/tmp/kitty-*` sockets with `kitty @ set-colors` |
| Quickshell | `~/.config/quickshell/config/generated/colors.json` | `Colors.qml` `FileView` + `watchChanges`; live, no hook |
| Hyprland | `~/.config/matugen/generated/hyprland-colors.lua` | `post_hook` runs `hyprctl reload` |
| fish | `~/.config/matugen/generated/fish-colors.fish` | Sourced in `interactiveShellInit`; new shells only, by design |

yazi is deliberately not templated; it inherits kitty's ANSI palette.

## matugen gotchas
- `config.toml` needs a `[config]` table, even an empty one.
- The file extension must match the real image format. A PNG named `.jpg` silently falls back to a default palette.
- `post_hook` runs under `sh`, not fish. POSIX loops must be wrapped in `sh -c '...'`.
- When debugging templates, diff the real output files, not stdout.

## Fixed kitty ANSI palette (decision, don't change)
- `color0`–`color15` are a fixed One Dark palette, independent of the wallpaper.
- Only UI chrome (background, foreground, cursor, selection, borders, tabs) is matugen-driven.
- Reason: TUIs need real red/green/yellow/… contrast, and Material You roles resolve to wallpaper-dependent hues.

## Hyprland Lua
- Load generated colours with `loadfile()` + `pcall`, never `require()`. `require()` can't reach absolute paths outside `~/.config/hypr/` and silently prefixes that directory.
- kitty's `listen_on` is ignored in `kitty.conf`. It must be passed as a launch flag in every kitty launch path in `binds.lua`.
- `xwayland`'s `force_zero_scaling` is a sibling of `misc`, not nested inside it.
- Monitor scale is `1.5` on purpose; `auto` caused pixelation in GeForce Now.
