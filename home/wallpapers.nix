{ ... }:

{
  # Symlink ~/Pictures/Wallpapers to the repo's dotfiles/wallpapers checkout
  # so wallpapers live in the repo (no re-downloads) and the Quickshell
  # wallpaper picker can scan them directly.
  home.file."Pictures/Wallpapers" = {
    type = "symlink";
    source = ../dotfiles/wallpapers;
  };
}
