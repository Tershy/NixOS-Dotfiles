{ ... }:

{
  # VSCodium config — linked recursively so matugen can write generated
  # colors.json next to settings.json at runtime.
  xdg.configFile."vscodium" = {
    source = ../dotfiles/vscodium;
    recursive = true;
  };
}
