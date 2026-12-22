# Agent lessons: don't fuck up again

QML / Quickshell pitfalls from the Control Center iteration (commit `b30c635` and follow-up fixes).

## 1. Check which module provides an attached property before using it
`WlrLayershell.layer` / `WlrLayershell.namespace` come from `Quickshell.Wayland`, **not** `Quickshell.Hyprland`. I imported only Hyprland in `ControlCenter.qml` and got "Non-existent attached object". Gemini's `CalendarPopup.qml` imports **both** `Quickshell.Hyprland` and `Quickshell.Wayland`.
- **Fix:** always check an existing working component (e.g. `CalendarPopup.qml`, `PopupHost.qml`, `ScalePopup.qml`) for the exact import set before copying a pattern.

## 2. QML auto-generates property change signals — don't redeclare them
In `EventStore.qml` I wrote `signal eventsChanged`, but `property var events` already gets an auto-generated `eventsChanged()` signal. That caused "Duplicate signal name: invalid override of property change signal or superclass signal".
- **Fix:** never declare a signal named `<PropertyName>Changed`. Use a different name (e.g. `eventsUpdated`) or just rely on the property change signal.

## 3. `TextInput` has no `background` property
I wrapped 5 `TextInput`s in the event form with `background: Rectangle { ... }`. Invalid — `TextInput` doesn't accept `background`. Got "Cannot assign to non-existent property 'background'".
- **Fix:** wrap `TextInput` in a `Rectangle` and use `anchors.fill: parent` / `anchors.margins`, or use `Rectangle` directly.

## 4. Make small, incremental changes
I wrote one ~900-line `ControlCenter.qml` with calendar + pomodoro + Spotify + event form + EventStore all at once. That produced 4 separate loading errors, each requiring its own debug cycle.
- **Fix:** build one pane at a time, verify it loads, then add the next.

## 5. Run `home-manager switch`, not just `home-manager build`
`home-manager build` only evaluates/derives — it does **not** update `~/.config` symlinks. I restarted quickshell against stale files twice because I only built.
- **Fix:** after editing `dotfiles/**` or `home/*.nix`, always run `home-manager switch -b backup --flake /etc/nixos#tershy` before testing.

## 6. General repo rules (from AGENTS.md)
- Inspect before editing; never assume a file's contents. Read the files involved and check real state first.
- Look things up instead of guessing. Read `.agents/rules/quickshell.md` before editing any `.qml` file; use Quickshell v0.3.0 docs only.
- Stay scoped. Small changes, only the files the task needs. Prefer the simple solution.
