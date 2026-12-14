{
  flake.modules.nixos.mime =
    { config, ... }:
    {
      preservation.preserveAt."/persist".users.${config.my.user}.directories = [
        {
          directory = ".local/share/mime";
          mode = "0700";
        }
      ];
    };
}
