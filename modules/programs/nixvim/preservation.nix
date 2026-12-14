{
  flake.modules.nixos.nixvim =
    { config, ... }:
    {
      preservation.preserveAt."/persist".users.${config.my.user}.directories = [
        {
          directory = ".local/state/nvim";
          mode = "0700";
        }
      ];
    };
}
