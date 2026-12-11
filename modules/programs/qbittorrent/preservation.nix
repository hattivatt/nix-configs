{
  flake.modules.nixos.qbittorrent =
    { config, ... }:
    {
      preservation.preserveAt."/persist".users.${config.my.user}.directories = [
        ".local/share/qBittorrent"
      ];
    };
}
