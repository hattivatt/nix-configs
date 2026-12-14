{
  flake.modules.nixos.foundryvtt =
    { config, ... }:
    {
      preservation.preserveAt."/persist".users.${config.my.user}.directories = [
        ".local/share/FoundryVTT"
      ];
    };
}
