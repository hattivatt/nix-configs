{ pkgs, ... }:
pkgs.aerc.overrideAttrs (old: {
  patches = (old.patches or [ ]) ++ [
    ./redraw-on-visibility-update.patch
  ];
})
