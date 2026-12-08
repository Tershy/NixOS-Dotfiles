# NixOS-Dotfiles

Tershy's NixOS desktop environment, built from scratch with Hyprland + Quickshell.

This is a **learning project**. It started as only the Quickshell part ([`Quickshell-rice-learn`](https://github.com/Tershy/Quickshell-rice-learn)); since moving from Arch (btw) to NixOS, the whole system lives here.

## Stack

| Component | Details |
|---|---|
| OS | NixOS 26.05, x86_64-linux, flake-based |
| User config | Home Manager `release-26.05`, standalone |
| Compositor | Hyprland 0.55.4, configured in native Lua |
| Bar / widgets | Quickshell 0.3.0 (QML) |
| Theming | matugen 4.0.0, dynamic and wallpaper-driven (see below) |
| Terminal / shell | kitty, fish (tide prompt), tmux |
| Files / editor | yazi, Neovim (LazyVim, not Nix-managed) |
| Wallpaper | awww |
| Login | SDDM (Wayland, `sddm-astronaut` theme, pixel_sakura), Bibata-Modern-Ice cursor |
| Font | Maple Mono NF |
| Hardware | Dell Vostro 3580: Intel UHD 620 (active renderer) + discrete AMD GPU (muxless PRIME) |

## Repository layout

```
.
├── flake.nix / flake.lock      # inputs, nixosConfigurations.nixos, homeConfigurations."tershy"
├── configuration.nix           # system entry point: imports only
├── hardware-configuration.nix
├── modules/                    # system features
│   ├── boot.nix  desktop.nix  fonts.nix  gaming.nix  graphics.nix  hardware.nix
│   ├── locale.nix  networking.nix  nix-settings.nix  packages.nix  sddm.nix
│   └── services.nix  shell.nix  users.nix
├── home.nix                    # Home Manager entry point: imports only
├── home/                       # user features
│   ├── cursor.nix  hyprland.nix  kitty.nix  matugen.nix  quickshell.nix
│   └── shell.nix  tmux.nix  yazi.nix
├── dotfiles/                   # sources linked into ~/.config by Home Manager
│   ├── hypr/                   # hyprland.lua + modules/ (binds, decorations, input, …)
│   ├── quickshell/             # shell.qml, config/Colors.qml, modules/{bar,popup,wallpaper,app_launcher}
│   ├── matugen/                # config.toml + templates/
│   ├── yazi/
│   └── themes/                 # old static themes, kept for reference, not linked
├── AGENTS.md, .agents/         # instructions, rules and skills for AI coding agents (Antigravity)
└── TODO.md                     # open fixes and planned features
```

## Applying changes

System config and Home Manager are **two independent pipelines** (standalone HM, deliberately not merged):

| Command | Alias | Applies |
|---|---|---|
| `sudo nixos-rebuild switch --flake /etc/nixos#nixos` | `nixrebuild` | `configuration.nix` + `modules/`: packages, drivers, services, hardware |
| `home-manager switch -b backup --flake /etc/nixos#tershy` | `homerebuild` | `home.nix` + `home/` + `dotfiles/`: fish, kitty, tmux, hypr, quickshell, matugen, yazi |

Nix flakes only see **git-tracked** files, so every new file must be `git add`-ed first (`dotadd` does `git add -A` in the repo).

Other aliases: `nixconf`, `homeconf`, `dotconf`, `flakeconf` open the matching part of the repo in Neovim. `y` is yazi with cd-on-exit. `dev` opens a tmux session with Neovim on the left and the `agy` agent on the right.

Files under `dotfiles/` are linked into `~/.config/*` by Home Manager and are read-only there. Edit them in the repo.

## Quickshell

The `shell.qml` entry point loads:

- **Bar:** workspaces, wallpaper button, clock, network, volume, battery, UI-scale button and popup, system tray, power menu (fullscreen overlay)
- **App launcher**
- **Wallpaper picker**
- **Popup host:** a shared slide-in card system used by the built-in notification server and the low-battery warning

IPC targets: `qs ipc call launcher toggle`, `qs ipc call WallpaperState togglePicker`.

The UI scale is set from the bar and persisted in Quickshell's state directory, so it survives restarts without a rebuild.

## Dynamic theming (matugen)

Picking a wallpaper runs `awww img <path>` and `matugen image <path> -t scheme-vibrant --source-color-index 0`. `--source-color-index 0` is required because a headless `Process` has no TTY for matugen's interactive prompt.

| App | Output | Reload mechanism |
|---|---|---|
| kitty | `~/.config/kitty/current-theme.conf` | `post_hook` loops live `/tmp/kitty-*` sockets via `kitty @ set-colors` |
| Quickshell | `~/.config/quickshell/config/generated/colors.json` | `Colors.qml`'s `FileView` + `watchChanges` reloads live |
| Hyprland | `~/.config/matugen/generated/hyprland-colors.lua` | `post_hook` runs `hyprctl reload`; loaded with `loadfile()` + `pcall` |
| fish | `~/.config/matugen/generated/fish-colors.fish` | sourced in `interactiveShellInit`, so new shells only |

**What's dynamic and what isn't.** yazi isn't templated; it inherits kitty's ANSI palette. That palette (`color0`–`color15`) is a fixed One Dark set, so terminal apps keep real red/green/yellow contrast on any wallpaper. Only the UI chrome follows the wallpaper.

**Facade pattern.** `Colors.qml` re-exposes matugen's Material You tokens under Catppuccin-style names (`barBg`, `surface0`, `text`, `sky`, …), so components never reference Material You names directly.

**Managed vs. generated files.** The templates and `config.toml` are HM-managed and read-only. The generated outputs are deliberately not managed, since matugen has to rewrite them at runtime.

## Reference repos (patterns studied, not copied)

- [end-4/dots-hyprland](https://github.com/end-4/dots-hyprland)
- [caelestia-dots/shell](https://github.com/caelestia-dots/shell)
- [Darkkal44/qylock](https://github.com/Darkkal44/qylock)

## Roadmap

See [`TODO.md`](TODO.md). Next up:

- Quickshell polish and shared animations
- A calendar popup on the clock
- Later, dated events with notifications and a pomodoro timer
