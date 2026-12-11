{
  flake.modules.nixos.desktop-apps =
    { pkgs, config, ... }:
    {
      environment.systemPackages = with pkgs; [
        nfs-utils
        acpid
        acpilight
        gvfs
        upower
        exfat
        btrfs-progs
        usbutils
        ffmpeg
        krita
        lxqt.lxqt-sudo
        mkvtoolnix
        spotify
        steam
        playerctl
        brightnessctl
        dragon-drop
        # exodus
        lxqt.pavucontrol-qt
        upscayl
        xdg-ninja
        yamlfmt
        yamllint
        glow
        imagemagick
        local.autoskip
        local.device-manager
        local.mergesubs
        local.rpr
        local.callrec
        local.booktest
      ];
      fonts.packages = with pkgs; [
        nerd-fonts.fira-code
        nerd-fonts.noto
        baekmuk-ttf
        open-sans
        weather-icons
      ];
      services = {
        libinput.enable = true;
      };
      programs.nm-applet.enable = true;
      hjem.users.${config.my.user}.xdg.config.files."autoskip/config.toml".text = ''
        title_words = ["remix", "cover", "mix"]
      '';
    };
}
