{
  flake.modules.nixos.yadisk =
    { pkgs, config, ... }:
    let
      user = config.my.user;
    in
    {
      hjem.users.${user} = {
        packages = with pkgs; [
          yandex-disk
        ];
        xdg.config.files."yandex-disk/config.cfg".text = ''
          auth="/home/${user}/.config/yandex-disk/passwd"
          dir="/home/${user}/Yandex.Disk"
          proxy="no"
        '';
      };
    };
}
