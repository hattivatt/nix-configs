{
  flake.modules.nixos.xkb =
    { config, ... }:
    {
      hjem.users.${config.my.user}.xdg.config.files."xkb/symbols".source = ./layouts;
    };
}
