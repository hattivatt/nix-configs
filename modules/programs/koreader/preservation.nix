{
  flake.modules.nixos.koreader =
    { config, ... }:
    {
      preservation.preserveAt."/persist".users.${config.my.user}.directories = [
        ".config/koreader"
      ];
    };
}
