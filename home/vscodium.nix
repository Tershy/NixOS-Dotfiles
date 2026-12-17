{ pkgs, ... }:

{
  # jq is used by matugen's post_hook to merge generated colorCustomizations
  # into ~/.config/VSCodium/User/settings.json while keeping it writable by VSCodium.
  home.packages = [ pkgs.jq ];
}
