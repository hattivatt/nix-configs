{ pkgs, ... }:
pkgs.wl-kbptr.overrideAttrs (old: {
  version = "0.4.1-unstable-2026-11-26";

  src = pkgs.fetchFromGitHub {
    owner = "hattivatt";
    repo = "wl-kbptr";
    rev = "be0f56dc231a78d3344237f658074120bb1a53be";
    hash = "sha256-aV7ETRiN1cMTHzUzeF2vZgiKSFhsmXcBszjursujHeA=";
  };
})
