{ pkgs, ... }:
pkgs.vimPlugins.hmts-nvim.overrideAttrs (old: {
  patches = (old.patches or [ ]) ++ [ ./nvim-0.12-treesitter-predicates.patch ];
})
