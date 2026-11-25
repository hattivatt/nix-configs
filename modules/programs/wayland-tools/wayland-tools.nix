{
  flake.modules.homeManager.wayland-tools =
    { pkgs, ... }:
    {
      home.packages = with pkgs; [
        wev
        slurp
        grim
        wl-clipboard
        gtk-layer-shell
        libnotify
      ];
    };
}
