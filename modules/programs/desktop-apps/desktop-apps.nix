{
  flake.modules.nixos.desktop-apps =
  { pkgs, ... }:
  {
    environment.systemPackages = with pkgs; [
      nfs-utils
      acpid
      acpilight
      gvfs
      lshw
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
      lxqt.pcmanfm-qt
      miller
      mkvtoolnix
      spotify
      steam
      playerctl
      wev
      wlr-which-key
      brightnessctl
      dragon-drop
      engrampa
      # exodus
      kitty
      p7zip
      gdu
      gtk-layer-shell
      lxqt.pavucontrol-qt
      rsync
      slurp
      grim
      tldr
      trash-cli
      tumbler
      upscayl
      vault-bin
      webp-pixbuf-loader
      wget
      wl-clipboard
      xdg-ninja
      yamlfmt
      yamllint
      cliphist
      lsof
      fzf
      dig
      libnotify
      devenv
      bubblewrap
      glow
      imagemagick
      ripgrep
      net-tools
      local.autoskip
      local.change_wp
      local.check_subs
      local.device-manager
      local.downloads_clear
      local.mergesubs
      local.rpr
      local.callrec
      local.booktest
    ];
    home.file.".gtk-bookmarks".text = ''
      file:///home/hattivatt/Downloads/Temporary Temporary
      file:///home/hattivatt/Downloads Downloads
      file:///home/hattivatt/Documents Documents
      file:///home/hattivatt/Projects Projects
      file:///home/hattivatt/Yandex.Disk Yandex.Disk
    '';
    xdg.configFile."autoskip/config.toml".text = ''
      title_words = ["remix", "cover", "mix"]
    '';
  };
}
