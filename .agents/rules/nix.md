---
trigger: glob
globs: "*.nix, flake.lock"
description: "NixOS, Home Manager and flake conventions for this repo: module layout, specialArgs, the two rebuild pipelines, writable paths, nixpkgs renames."
---

# Nix / Home Manager rules

## Structure
- One feature per file: system features in `modules/`, user features in `home/`. `configuration.nix` and `home.nix` only import. A new module must be added to the imports list **and** `git add`-ed.
- `modules/packages.nix` groups `environment.systemPackages` under category comments (Editors, Network, Hyprland / desktop, …). Put new packages in the right group. Feature-specific packages can live in their own module (as `graphics.nix`, `gaming.nix` and `sddm.nix` do).
- Use a flake input in a system module in three steps: add it to the `outputs` argument list, add it to `specialArgs`, and list it in the module header (`{ pkgs, myInput, ... }:`). Missing any one of these leaves it out of scope.
- Packages from flake inputs: `myInput.packages.${hostSystem}.default`, with `hostSystem = pkgs.stdenv.hostPlatform.system` (see `packages.nix`).
- New inputs get `inputs.nixpkgs.follows = "nixpkgs"` where the flake supports it, to avoid duplicate nixpkgs pins.

## Two independent pipelines
- `homeConfigurations."tershy"` is standalone Home Manager built from `nixpkgs.legacyPackages.x86_64-linux`. It has no `extraSpecialArgs` and does **not** inherit `nixpkgs.config.allowUnfree` from `modules/nix-settings.nix`.
- HM must always run with `-b backup`.

## Writable vs. managed paths
- HM-linked files are read-only symlinks into the Nix store. Anything written at runtime must stay outside HM's control: matugen outputs, Quickshell state, wallpapers.
- The `xdg.configFile."…".recursive = true` entries are deliberate. They create real directories with per-file symlinks, so runtime files can sit beside managed ones. Don't change them to a single directory symlink.
- Something that hit us concretely: a generated `colors.json` committed into `dotfiles/quickshell` got swept into the HM link and became read-only. Generated files never go in the repo.
- When a repo path must stay writable at runtime, use `config.lib.file.mkOutOfStoreSymlink`, not `source =`.

## nixpkgs renames already hit
- `vaapiIntel` → `intel-vaapi-driver`
- `vaapiVdpau` → `libva-vdpau-driver`
- `amdvlk` is removed (RADV ships with Mesa)

Always confirm attribute names with `nix search nixpkgs <name> 2>/dev/null`.
