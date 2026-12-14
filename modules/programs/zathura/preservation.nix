{
  flake.modules.nixos.zathura =
    { config, ... }:
    {
      preservation.preserveAt."/persist".users.${config.my.user}.directories = [
        {
          directory = ".local/share/zathura";
          mode = "0700";
        }
      ];
    };
}
