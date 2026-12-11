{ ... }:

{
  # OpenCode CLI config — selects the matugen-generated wallpaper theme.
  xdg.configFile."opencode" = {
    source = ../dotfiles/opencode;
    recursive = true;
  };
}
