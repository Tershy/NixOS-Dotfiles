# TODO

Agents: read this when starting a task; tick items off (with a one-line note) when done.

## Fixes (from the 2026-11-01 review, re-checked 2026-12-08)
- [ ] Remove unused flake inputs `nixpkgs-unstable` and `nixpkgs-wayland` from `flake.nix`
- [ ] Fix the stale comment in `home/quickshell.nix` (still talks about Stage 2 and a committed `colors.json`)
- [ ] `dotfiles/quickshell/modules/bar/Bluetooth.qml` is a one-line stub: implement it or remove it
- [ ] Declare in Nix: `hyprlauncher`, `hyprlock`, `brightnessctl`, `playerctl` (none are in `modules/packages.nix`)
- [ ] PipeWire is not declared in any module, but `Volume.qml` and the `wpctl` binds need it. Check whether it's actually running and declare `services.pipewire` explicitly
- [ ] `SUPER+P` is bound twice in `binds.lua` (pseudo-tiling and hyprshot): resolve
- [ ] Logout runs unmanaged `~/.local/share/quickshell-lockscreen/lock.sh`: make it reproducible
- [ ] Replace hardcoded `/home/tershy/` in `decorations.lua` and `PowerMenu.qml` (e.g. `os.getenv("HOME")`, `Quickshell.env("HOME")`)
- [ ] Verify the discrete GPU model with `lspci` (the repo has said both Radeon 520 and R5 M435)
- [ ] Rubik is listed as the UI font but isn't in `modules/fonts.nix`: check `fc-list | grep -i rubik`, then declare it or drop it
- [x] `agy` CLI: deliberately installed outside Nix (`~/.local/bin/agy`, self-updating). GUI app, if wanted: `antigravity` / `antigravity-fhs` from nixpkgs

## Quickshell polish
- [ ] Migrate `clockPill` and `powerPill` in `Bar.qml` off `Pill` (dead-hit-area bug). Required before the calendar.
- [ ] Shared animation singleton in `config/` (durations + easing curves), based on the existing `PopupHost` slide/ease
- [ ] Apply it to the existing popups and overlays: PowerMenu fade, ScalePopup, WallpaperPicker, AppLauncher

## Features
- [ ] Calendar popup when clicking the clock
- [ ] Later: dated events (exams, etc.) with notifications. State lives in a runtime JSON file under `Quickshell.statePath`
- [ ] Later: pomodoro timer
- [ ] Wallpaper picker UI redesign, plus a scheme-type selector (`scheme-vibrant` / `scheme-tonal-spot`) instead of the hardcoded `-t`
- [ ] `~/Pictures/Wallpapers` via `mkOutOfStoreSymlink` to the repo checkout
- [ ] Consider merging `nixrebuild` + `homerebuild` into one command once the setup stabilises
