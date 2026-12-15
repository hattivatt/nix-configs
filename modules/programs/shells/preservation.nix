{
  flake.modules.nixos.shells =
    { config, ... }:
    {
      preservation.preserveAt."/persist".users.${config.my.user}.directories = [
        ".config/nushell"
        ".config/zsh"
        ".local/share/zoxide"
      ];
    };
}
