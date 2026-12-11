{ ... }:

{
  # Symlink per-file into ~/.config/quickshell (real directories) so runtime
  # generated files like config/generated/colors.json can live alongside managed
  # dotfiles without becoming read-only Nix store links.
  xdg.configFile."quickshell" = {
    source = ../dotfiles/quickshell;
    recursive = true;
  };
}
