{
  flake.modules.nixos.yadisk =
    { config, ... }:
    {
      preservation.preserveAt."/persist".users.${config.my.user}.directories = [
        "Yandex.Disk"
        ".config/yandex-disk"
      ];
    };
}
