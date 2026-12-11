{ pkgs, ... }:
pkgs.wl-kbptr.overrideAttrs (old: {
  version = "0.4.1-unstable-2026-12-11";

  src = pkgs.fetchFromGitHub {
    owner = "hattivatt";
    repo = "wl-kbptr";
    rev = "03ed28cb23800c89a397dcb16ff016bfa879cefa";
    hash = "sha256-/usCsEUJ4n6GqWboD/ZqAL5TXIuJ+BIhU+zjDreKdrw=";
  };
})
