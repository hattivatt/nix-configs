{ inputs, ... }:
{
  flake.modules.nixos.system-desktop = {
    imports = with inputs.self.modules.nixos; [
      system-cli
      nix-gc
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
      xkb
      koreader
      wayland-tools
      pcmanfm-qt
      qbittorrent
      wl-kbptr
      yadisk
      tundra
      cleanup
      portals
      foundryvtt
      gopass
      helium
      foot
      kitty
      fuzzel
      imv
      swaync
      chats
      zathura
      mpv
      ssh
      mime
      quickshell
      cliphist
      flameshot
      syncthing
      agents-desktop
      theme
      zen-browser
    ];
  };
  flake.modules.homeManager.system-desktop = {
    imports = with inputs.self.modules.homeManager; [
      system-cli
      obsidian
      theme
    ];
  };
}
