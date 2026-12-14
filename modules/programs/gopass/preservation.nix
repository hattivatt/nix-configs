{
  flake.modules.nixos.gopass =
    { config, ... }:
    {
      preservation.preserveAt."/persist".users.${config.my.user}.directories = [
        ".local/share/pass"
        ".local/share/passage"
      ];
    };
}
