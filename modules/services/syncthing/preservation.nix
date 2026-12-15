{
  flake.modules.nixos.syncthing =
    { config, ... }:
    {
      preservation.preserveAt."/persist".users.${config.my.user}.directories = [
        {
          directory = ".local/state/syncthing";
          mode = "0700";
        }
      ];
    };
}
