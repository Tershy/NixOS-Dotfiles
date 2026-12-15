# TODO

Agents: read this when starting a task; tick items off (with a one-line note) when done.

## Fixes (from the 2026-11-01 review, re-checked 2026-12-08)
- [x] Remove unused flake inputs `nixpkgs-unstable` and `nixpkgs-wayland` from `flake.nix` (removed both inputs from `flake.nix`)
- [x] Fix the stale comment in `home/quickshell.nix` (still talks about Stage 2 and a committed `colors.json`) (updated comment to explain per-file symlinks for runtime `colors.json`)
- [x] `dotfiles/quickshell/modules/bar/Bluetooth.qml` is a one-line stub: implement it or remove it (removed unused 1-line stub `Bluetooth.qml`)
- [x] Declare in Nix: `hyprlauncher`, `hyprlock`, `brightnessctl`, `playerctl` (none are in `modules/packages.nix`) (added all 4 to `modules/packages.nix`)
- [x] PipeWire is not declared in any module, but `Volume.qml` and the `wpctl` binds need it. Check whether it's actually running and declare `services.pipewire` explicitly (verified `pipewire`, `pipewire-pulse`, `wireplumber` active; declared `services.pipewire` + `security.rtkit` in `modules/hardware.nix`)
- [x] `SUPER+P` is bound twice in `binds.lua` (pseudo-tiling and hyprshot): resolve (moved `pseudo()` to `SUPER+SHIFT+P`, kept `hyprshot -m region` on `SUPER+P`)
- [x] Logout runs unmanaged `~/.local/share/quickshell-lockscreen/lock.sh`: make it reproducible (file didn't exist; replaced with `uwsm stop || hyprctl dispatch exit` in `PowerMenu.qml`)
- [x] Replace hardcoded `/home/tershy/` in `decorations.lua` and `PowerMenu.qml` (e.g. `os.getenv("HOME")`, `Quickshell.env("HOME")`) (used `os.getenv("HOME")` in `decorations.lua`; `PowerMenu.qml` path removed with Logout fix)
- [x] Verify the discrete GPU model with `lspci` (the repo has said both Radeon 520 and R5 M435) (`lspci`: `AMD/ATI Jet PRO [Radeon R5 M230 / R7 M260DX / Radeon 520/610 Mobile] (rev c3)`)
- [x] Rubik is listed as the UI font but isn't in `modules/fonts.nix`: check `fc-list | grep -i rubik`, then declare it or drop it (`fc-list` empty and Rubik isn't referenced in any config; dropped)
- [x] `agy` CLI: deliberately installed outside Nix (`~/.local/bin/agy`, self-updating). GUI app, if wanted: `antigravity` / `antigravity-fhs` from nixpkgs

## Quickshell polish
- [x] Migrate `clockPill` and `powerPill` in `Bar.qml` off `Pill` (dead-hit-area bug). Required before the calendar. (replaced both `Pill` wrappers in `Bar.qml` with plain `Rectangle`s + explicit `implicitWidth`/`implicitHeight`)
- [x] Shared animation singleton in `config/` (durations + easing curves), based on the existing `PopupHost` slide/ease (added `config/Motion.qml`)
- [x] Apply it to the existing popups and overlays: PowerMenu fade, ScalePopup, WallpaperPicker, AppLauncher (applied `Motion` to `PopupHost`, `PopupCard`, `PowerMenu`, `ScalePopup`, `WallpaperPicker`, and `AppLauncher`)
- [x] Fix notification module clipping off screen (scaled `col.width`, `rightMargin`, `spacing` in `PopupHost.qml`, bumped `implicitWidth` to `Math.round(384 * Colors.scale)`, and scaled timeout bar in `PopupCard.qml`)

## Features
- [x] Calendar popup when clicking the clock (CalendarPopup.qml wired to clock click in Bar.qml via clicked signal)
- [ ] Control Center: calendar (top 50%), pomodoro (bottom-left 25%), Spotify (bottom-right 75%) with in-app event form
- [ ] Dated events (exams, lectures, meetings) with notifications — state JSON under `Quickshell.statePath`
- [ ] Pomodoro timer with selectable preset timers
- [x] Wallpaper picker UI redesign, plus a scheme-type selector (`scheme-vibrant` / `scheme-tonal-spot`) instead of the hardcoded `-t` (preview panel at top, dynamic grid columns, scheme selector buttons, empty/scan-error states)
- [x] `~/Pictures/Wallpapers` via `mkOutOfStoreSymlink` to the repo checkout (home.file.source copies dotfiles/wallpapers/ to ~/Pictures/Wallpapers; find -L follows the symlink in WallpaperState.qml)
- [x] Dynamic theming: add VSCodium as a matugen template target (like kitty, quickshell, hyprland, fish)
- [ ] Consider merging `nixrebuild` + `homerebuild` into one command — declined, keeping two separate pipelines is fine
- [ ] Style `hyprlock` to match `sddm-astronaut-theme` (`pixel_sakura`)
