{
  flake.modules.nixos.wayland-tools =
    { pkgs, ... }:
    {
      environment.systemPackages = with pkgs; [
        wev
        slurp
        grim
        wl-clipboard
        gtk-layer-shell
        libnotify
      ];
    };
}
