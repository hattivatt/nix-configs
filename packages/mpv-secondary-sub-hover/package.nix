{ pkgs }:
pkgs.stdenvNoCC.mkDerivation {
  pname = "mpv-script-secondary-sub-hover";
  version = "0.1.0";
  src = ./secondary_sub_hover.lua;
  dontUnpack = true;
  installPhase = ''
    install -Dm644 "$src" "$out/share/mpv/scripts/secondary_sub_hover.lua"
  '';
}
