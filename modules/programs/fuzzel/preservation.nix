{
  flake.modules.nixos.fuzzel =
    { config, ... }:
    {
      preservation.preserveAt."/persist".users.${config.my.user}.directories = [
        ".cache/fuzzel"
      ];
    };
}
