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
- [ ] Control Center: calendar + events implemented (`ControlCenter.qml`); Pomodoro (`bottom-left`) and Spotify (`bottom-right`) still pending
- [x] Dated events (exams, lectures, meetings) with notifications — state JSON under `Quickshell.statePath` (implemented in `EventStore.qml` + `ControlCenter.qml` with `notify-send` reminders)
- [x] Pomodoro timer with selectable preset timers (added `PomodoroState.qml`, `PomodoroPopup.qml`, and `PomodoroButton.qml` next to `WallpaperButton` with presets + custom minutes)
- [x] Wallpaper picker UI redesign, plus a scheme-type selector (`scheme-vibrant` / `scheme-tonal-spot`) instead of the hardcoded `-t` (preview panel at top, dynamic grid columns, scheme selector buttons, empty/scan-error states)
- [x] `~/Pictures/Wallpapers` via `mkOutOfStoreSymlink` to the repo checkout (home.file.source copies dotfiles/wallpapers/ to ~/Pictures/Wallpapers; find -L follows the symlink in WallpaperState.qml)
- [x] Dynamic theming: add VSCodium as a matugen template target (like kitty, quickshell, hyprland, fish)
- [ ] Consider merging `nixrebuild` + `homerebuild` into one command — declined, keeping two separate pipelines is fine
- [ ] Style `hyprlock` to match `sddm-astronaut-theme` (`pixel_sakura`)
- [ ] Google Calendar integration in Control Center (read-only `.ics` feed or two-way sync via `gcalcli` / `vdirsyncer` + `khal`)
- [ ] Merge Wi-Fi (`Network.qml`) and Bluetooth (`Bluetooth.qml`) bar modules into one command-center-style module combining everything currently in both, opening on hover (if possible) or on click

## Codebase audit (2026-12-16)

### Bugs & errors
- [x] Fix VSCodium + matugen integration: rename `xdg.configFile."vscodium"` in `home/vscodium.nix` and `output_path` in `dotfiles/matugen/config.toml` to `VSCodium`, remove invalid `"import": ["colors.json"]` and duplicate `terminal.integrated.cursorStyle` keys in `dotfiles/vscodium/User/settings.json`, and rewrite `dotfiles/matugen/templates/vscodium-colors.json` to use valid matugen tokens (without duplicate keys, comments, or trailing commas) (moved settings to `VSCodium/User/settings.json`, added `matugen-theme` local extension in `~/.vscode-oss/extensions/matugen-theme/`, and rewrote template with valid Material You tokens)
- [x] Fix trailing space in `dotfiles/yazi/yazi.toml` (`use = "edit "` -> `use = "edit"`) so `.lua` files open in `nvim` (removed trailing space in `yazi.toml`)
- [x] Fix `Colors.primary` (undefined in `Colors.qml`) in `dotfiles/quickshell/modules/wallpaper/WallpaperPicker.qml` (use `Colors.sky`) (replaced `Colors.primary` with `Colors.sky`)
- [x] Clear `root.wallpapers` before rescanning in `dotfiles/quickshell/modules/wallpaper/WallpaperState.qml` so deleted/renamed wallpapers don't stay stale (cleared `root.wallpapers` when starting scan)
- [x] Move `clockPill` click `MouseArea` onto the outer `Rectangle` in `dotfiles/quickshell/modules/bar/Bar.qml` (padding is currently a dead hit area) (added `MouseArea` on `clockPill`)
- [x] Guard `e.keywords` against undefined/null in `dotfiles/quickshell/modules/app_launcher/AppLauncher.qml` and wrap `JSON.parse` in `try/catch` in `AppLauncherState.qml` (added both guards)

### Minor issues & inconsistencies
- [x] Add `--flake /etc/nixos#nixos` to `nixrebuild` alias and update stale `agy --model gemini-3.8` in `home/shell.nix` (added `--flake /etc/nixos#nixos` and dropped `--model gemini-3.8`)
- [ ] Align Hyprland monitor `scale` (`monitors.lua` `1` vs `1.5` in theming rule) and cursor size (`env.lua` `16` vs `24` in `sddm.nix`/`cursor.nix`)
- [ ] Declare `hermes` in `modules/packages.nix` (bound to `SUPER+H` in `dotfiles/hypr/modules/binds.lua`) or remove the bind
- [x] Set `font.family: "Maple Mono NF"` in `dotfiles/quickshell/modules/bar/WallpaperButton.qml` (added `font.family: "Maple Mono NF"`)
- [x] Replace hardcoded animation durations in `Workspaces.qml` and `AppLauncher.qml` with `Motion.*` (migrated both to `Motion.fast` / `Motion.normal` / `Motion.easeOut` / `Motion.easeInOut`)
- [x] Pass `--listen-on unix:/tmp/kitty-{kitty_pid}` when launching `wlctl` in `dotfiles/quickshell/modules/bar/Network.qml` (added `--listen-on` flag)
- [x] Move `PowerMenu`, `ScalePopup`, and `CalendarPopup` out of `RowLayout` in `dotfiles/quickshell/modules/bar/Bar.qml` and deduplicate `powerPill` `MouseArea`s (moved popups to `Bar` root; kept `powerPill` + `powerButton` click handlers working)

### Optimizations & cleanups
- [x] Enable `cache: true` and set `sourceSize` on `Image`s in `dotfiles/quickshell/modules/wallpaper/WallpaperPicker.qml` to avoid full-res decoding on every open/scroll (enabled `cache: true` and added `sourceSize` for preview and grid thumbnails)
- [ ] Switch `home/wallpapers.nix` to `mkOutOfStoreSymlink` so wallpapers aren't copied into `/nix/store` on every rebuild
- [ ] Evaluate reducing `blur.passes` in `dotfiles/hypr/modules/decorations.lua` or `ScreenFrame.qml` `MultiEffect`/`layer.samples` if Intel UHD 620 animations stutter
- [ ] Clean up redundant `custom-sddm-astronaut` in `modules/sddm.nix`, unused `libva-vdpau-driver` in `modules/graphics.nix`, and merge the three `hl.config()` calls in `dotfiles/hypr/modules/layouts.lua` (`layouts.lua` merged; `sddm.nix`/`graphics.nix` pending)
