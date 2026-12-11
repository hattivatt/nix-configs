{
  flake.modules.nixos.flatpak =
    { config, ... }:
    {
      preservation.preserveAt."/persist" = {
        directories = [
          "/var/lib/flatpak"
        ];
        users.${config.my.user}.directories = [
          ".var/app"
          {
            directory = ".local/share/flatpak";
            mode = "0700";
          }
        ];
      };
    };
}
