# NixOS-Dotfiles: agent instructions

Tershy's NixOS desktop, built from scratch as a **learning project**: NixOS + standalone Home Manager + Hyprland + Quickshell, themed live by matugen. Because the point is learning, explain what you change and why; don't just change it.

## Stack (verified 2026-12-08)

- NixOS 26.05, flake-based (`nixpkgs` → `nixos-26.05`), x86_64-linux, hostname `nixos`, user `tershy`
- Home Manager `release-26.05`, **standalone** (`homeConfigurations."tershy"`), not a NixOS module
- Hyprland 0.55.4, configured in native Lua: `dotfiles/hypr/hyprland.lua` + `dotfiles/hypr/modules/*.lua`
- Quickshell 0.3.0 (QML), matugen 4.0.0
- kitty, fish (tide prompt), tmux, yazi; Neovim is LazyVim + Mason and deliberately **not** Nix-managed
- Hardware: Dell Vostro 3580, Intel UHD 620 is the active Wayland renderer; discrete AMD GPU in muxless PRIME

## Repository layout

- `flake.nix`: inputs, `nixosConfigurations.nixos`, `homeConfigurations."tershy"`. Flake inputs reach system modules through `specialArgs`.
- `configuration.nix`: imports only. Every system feature lives in `modules/*.nix`.
- `home.nix`: imports only. Every user feature lives in `home/*.nix`.
- `dotfiles/`: sources for `~/.config/{hypr,quickshell,matugen,yazi}`, linked by Home Manager (`xdg.configFile`, `recursive = true`). Edit files here, never in `~/.config`.
- `dotfiles/themes/`: old static themes, intentionally not linked. Leave them alone.
- `TODO.md`: open fixes and planned features. Read it when starting a task; tick items off when you finish them.

## Applying changes

| Changed files | Command (fish alias) | Who runs it |
|---|---|---|
| `dotfiles/**`, `home/*.nix`, `home.nix` | `home-manager switch -b backup --flake /etc/nixos#tershy` (`homerebuild`) | You may run it |
| `modules/*.nix`, `configuration.nix`, system parts of `flake.nix` | `sudo nixos-rebuild switch --flake /etc/nixos#nixos` (`nixrebuild`) | **Ask me; I run it** |

Always `git add -A` first: flakes ignore untracked files, so an unstaged new file silently does not exist. Your shell may not be fish, so use the full commands, not the aliases. The `rebuild-verify` skill has the full procedure.

## How to work

1. **Inspect before editing.** Read the files involved and check real state (`git status`, command output) first. Never assume a file's contents or a package's attribute name.
2. **Plan, then change.** For anything beyond a one-line fix, describe the plan and the reason in a few lines before editing. Afterwards, summarise what changed and why.
3. **Stay scoped.** Small changes, only the files the task needs. Prefer the simple solution; when asked to simplify, simplify.
4. **Look things up instead of guessing.** nixpkgs attributes: `nix search nixpkgs <name> 2>/dev/null`. nixpkgs renames happen (see the nix rule). If still unsure, say so.
5. **Docs:** Quickshell → https://quickshell.org/docs/v0.3.0 only. Older docs and model memory have produced wrong property names here before. Hyprland → the 0.55.x Lua config.
6. **Reference repos** (end-4/dots-hyprland, caelestia-dots/shell, Darkkal44/qylock): read them for patterns only; never copy code from them.
7. **Domain rules:** before editing any `.qml` file, read `.agents/rules/quickshell.md`; before editing any `.nix` file, read `.agents/rules/nix.md`; for colours, wallpapers, matugen or Hyprland Lua, read `.agents/rules/theming.md`.

## Hard limits

- Never run `sudo`, `nixos-rebuild switch`, garbage collection, or anything that changes the system outside this repo. Ask me instead. (`nixos-rebuild build` without sudo is fine for checking that the config evaluates.)
- Never `git push`, `git reset --hard`, force anything, or rewrite history. Commit only when I ask.
- Never edit `hardware-configuration.nix`. Never edit `flake.lock` except through `nix flake update` when I ask.
- Never write matugen's generated outputs or anything under `~/.config` directly.
