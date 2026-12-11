{
  flake.modules.nixos.serverkeys =
    { config, ... }:
    {
      preservation.preserveAt."/persist".users.${config.my.user}.directories = [
        ".config/sops"
        {
          directory = ".local/share/gnupg";
          mode = "0700";
        }
        {
          directory = ".local/share/pki";
          mode = "0700";
        }
      ];
    };
}
