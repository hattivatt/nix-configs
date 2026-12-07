{ inputs, ... }:
{
  flake.modules.nixos.system-desktop = {
    imports = with inputs.self.modules.nixos; [
      system-cli
      nix-gc
      agents
      hyprland
      desktop-envs
      desktop-apps
      flatpak
      obsidian-plugins
      greetd
      rebuild
      docker
      udisks
      kdeconnect
    ];
  };
  flake.modules.homeManager.system-desktop = {
    imports = with inputs.self.modules.homeManager; [
      system-cli
      agents-desktop
      chats
      desktop-apps
      desktop-envs
      koreader
      flatpak
      flyctl
      foot
      kitty
      fuzzel
      hyprland
      imv
      k9s
      mpv
      obsidian
      # pass
      gopass
      quickshell
      theme
      tundra
      wl-kbptr
      yadisk
      zathura
      zen-browser
      helium
      xkb
      flameshot
      swaync
      syncthing
      foundryvtt
      udisks
      mime
      qbittorrent
      ssh
      portals
      wayland-tools
      pcmanfm-qt
      cliphist
      cleanup
    ];
  };
}
