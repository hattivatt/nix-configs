{
  flake.modules.nixos.helium =
    { config, ... }:
    {
      preservation.preserveAt."/persist".users.${config.my.user}.directories = [
        ".config/helium"
        ".config/net.imput.helium"
      ];
    };
}
