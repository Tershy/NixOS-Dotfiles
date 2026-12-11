{ ... }:

{
  # Copy wallpapers from dotfiles/wallpapers/ to ~/Pictures/Wallpapers
  # so wallpapers live in the repo (no re-downloads) and the Quickshell
  # wallpaper picker can scan them directly. Changes require a rebuild
  # to pick up new wallpapers.
  home.file."Pictures/Wallpapers".source = ../dotfiles/wallpapers;
}
