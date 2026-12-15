{
  flake.modules.nixos.hyprland =
    { config, ... }:
    {
      preservation.preserveAt."/persist".users.${config.my.user}.directories = [
        {
          directory = ".local/share/hyprland";
          mode = "0700";
        }
      ];
    };
}
