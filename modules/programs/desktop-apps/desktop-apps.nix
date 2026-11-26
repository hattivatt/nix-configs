{
  flake.modules.nixos.desktop-apps =
    { pkgs, ... }:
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
    };
  flake.modules.homeManager.desktop-apps =
    { pkgs, ... }:
    {
      home.packages = with pkgs; [
        krita
        lxqt.lxqt-sudo
        mkvtoolnix
        spotify
        steam
        playerctl
        brightnessctl
        dragon-drop
        # exodus
        kitty
        lxqt.pavucontrol-qt
        upscayl
        xdg-ninja
        yamlfmt
        yamllint
        cliphist
        glow
        imagemagick
        local.autoskip
        local.device-manager
        local.downloads_clear
        local.mergesubs
        local.rpr
        local.callrec
        local.booktest
      ];
      xdg.configFile."autoskip/config.toml".text = ''
        title_words = ["remix", "cover", "mix"]
      '';
    };
}
