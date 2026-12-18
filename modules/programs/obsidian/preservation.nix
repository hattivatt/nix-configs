{
  flake.modules.nixos.obsidian =
    { config, ... }:
    {
      preservation.preserveAt."/persist".users.${config.my.user}.directories = [
        ".config/obsidian"
        "Notes"
      ];
    };
}
