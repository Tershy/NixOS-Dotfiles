---
name: rebuild-verify
description: Apply and verify changes in this NixOS repo. Use after editing any .nix, .lua or .qml file, or whenever asked to rebuild, apply or test changes.
---

# Rebuild and verify

1. **Stage.** Run `git status`, then `git add -A`. Flakes ignore untracked files.

2. **Pick the pipeline** from the changed paths:
   - `dotfiles/**`, `home/*.nix` or `home.nix` → Home Manager (step 3)
   - `modules/*.nix`, `configuration.nix`, or system parts of `flake.nix` → system (step 4)
   - If both apply, do the system one first.

3. **Home Manager (you may run this).**
   - Optional dry check: `home-manager build --flake /etc/nixos#tershy`
   - Apply: `home-manager switch -b backup --flake /etc/nixos#tershy`
   - If it fails, read the first real error (not the trace tail), explain it, and fix it.

4. **System (you may NOT switch).**
   - Check that it evaluates and builds: `nixos-rebuild build --flake /etc/nixos#nixos`. No sudo is needed; it leaves a `result` link, which is gitignored.
   - Then stop and give me the exact command to run: `sudo nixos-rebuild switch --flake /etc/nixos#nixos`.
   - Wait for my output before continuing.

5. **Verify the result.**
   - **Hyprland Lua:** `hyprctl reload`, then `hyprctl configerrors`.
   - **Quickshell:** confirm it reloaded without QML errors. Exercise IPC with `qs ipc call <target> <function>`, and popups or notifications with `notify-send "test" "body"`.
   - **Visual changes:** tell me exactly what to look at. You can't see my screen.

6. **Report** in a few lines: what changed, which commands ran, the result, and anything still unverified.
