{
  flake.modules.nixos.vcs =
    { config, ... }:
    {
      preservation.preserveAt."/persist".users.${config.my.user}.directories = [
        ".config/jj/repos"
      ];
    };
}
