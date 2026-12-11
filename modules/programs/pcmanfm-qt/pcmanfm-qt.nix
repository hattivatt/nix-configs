{
  flake.modules.nixos.pcmanfm-qt =
    { pkgs, config, ... }:
    let
      user = config.my.user;
    in
    {
      hjem.users.${user} = {
        packages = with pkgs; [
          lxqt.pcmanfm-qt
          engrampa
          webp-pixbuf-loader
          tumbler
        ];
        files.".gtk-bookmarks".text = ''
          file:///home/${user}/Downloads/Temporary Temporary
          file:///home/${user}/Downloads Downloads
          file:///home/${user}/Documents Documents
          file:///home/${user}/Projects Projects
          file:///home/${user}/Yandex.Disk Yandex.Disk
        '';
      };
    };
}
