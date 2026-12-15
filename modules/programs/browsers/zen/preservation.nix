{
  flake.modules.nixos.zen-browser =
    { config, ... }:
    {
      preservation.preserveAt."/persist".users.${config.my.user}.directories = [
        ".config/zen"
      ];
    };
}
