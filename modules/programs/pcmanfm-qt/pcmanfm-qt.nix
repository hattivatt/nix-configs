{
  flake.modules.homeManager.pcmanfm-qt =
    { pkgs, ... }:
    {
      home.packages = with pkgs; [
        lxqt.pcmanfm-qt
        engrampa
        webp-pixbuf-loader
        tumbler
      ];
      home.file.".gtk-bookmarks".text = ''
        file:///home/hattivatt/Downloads/Temporary Temporary
        file:///home/hattivatt/Downloads Downloads
        file:///home/hattivatt/Documents Documents
        file:///home/hattivatt/Projects Projects
        file:///home/hattivatt/Yandex.Disk Yandex.Disk
      '';
    };
}
