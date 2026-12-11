{
  flake.modules.nixos.server-apps =
    { config, ... }:
    {
      preservation.preserveAt."/persist".users.${config.my.user}.directories = [
        "Projects"
        "Notes"
      ];
    };
}
