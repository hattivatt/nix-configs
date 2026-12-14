{
  flake.modules.nixos.herdr =
    { config, ... }:
    {
      preservation.preserveAt."/persist".users.${config.my.user}.directories = [
        ".config/herdr"
        ".local/state/herdr"
      ];
    };
}
