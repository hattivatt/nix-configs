{
  flake.modules.nixos.aerc =
    { config, ... }:
    {
      preservation.preserveAt."/persist".users.${config.my.user}.directories = [
        {
          directory = ".local/state/aerc";
          mode = "0700";
        }
      ];
    };
}
