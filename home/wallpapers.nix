{ ... }:

{
  # Symlink ~/Pictures/Wallpapers to the repo's dotfiles/wallpapers checkout
  # so the Quickshell wallpaper picker can scan it. The user drops wallpaper
  # images (*.jpg, *.png, *.webp) into dotfiles/wallpapers/ and they appear
  # in the picker without needing a rebuild.
  home.file."Pictures/Wallpapers" = {
    type = "symlink";
    source = ../dotfiles/wallpapers;
  };
}
