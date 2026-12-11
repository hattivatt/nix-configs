{
  flake.modules.nixos.desktop-apps =
    { config, ... }:
    {
      preservation.preserveAt."/persist".users.${config.my.user}.directories = [
        "Downloads"
        "Documents"
        "Pictures"
        "Projects"
        ".config/Exodus"
        ".config/kdeconnect"
        ".config/spotify"
        ".steam"
        {
          directory = ".local/state/wireplumber";
          mode = "0700";
        }
      ];
    };
}
