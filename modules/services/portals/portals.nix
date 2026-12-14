{
  flake.modules.nixos.portals =
    { pkgs, config, ... }:
    {
      xdg.portal = {
        enable = true;
        extraPortals = with pkgs; [
          lxqt.xdg-desktop-portal-lxqt
          xdg-desktop-portal-termfilechooser
        ];
        config.hyprland = {
          default = [ "lxqt" ];
          "org.freedesktop.impl.portal.FileChooser" = [ "termfilechooser" ];
          "org.freedesktop.impl.portal.ScreenCast" = [ "hyprland" ];
          "org.freedesktop.impl.portal.Screenshot" = [ "hyprland" ];
        };
      };
      hjem.users.${config.my.user} = {
        xdg.config.files."xdg-desktop-portal-termfilechooser/config".text = ''
          [filechooser]
          cmd=${pkgs.xdg-desktop-portal-termfilechooser}/share/xdg-desktop-portal-termfilechooser/yazi-wrapper.sh
          default_dir=$HOME
          env=TERMCMD=foot -a termfilechooser -T termfilechooser
          env=PATH="$PATH:/etc/profiles/per-user/hattivatt/bin:/run/current-system/sw/bin"
          create_help_file=1
          open_mode=suggested
          save_mode=last
        '';
        xdg.config.files."lxqt/filedialog.conf".text = ''
          [Sizes]
          SplitterPos=200
          WindowSize=@Size(1193 759)

          [View]
          BigIconSize=48
          Mode=Detailed
          ScrollPerPixel=true
          ShowThumbnails=true
          SmallIconSize=24
          SortColumn=name
          SortFolderFirst=true
          SortOrder=ascending
          ThumbnailIconSize=128
        '';
      };
    };
}
