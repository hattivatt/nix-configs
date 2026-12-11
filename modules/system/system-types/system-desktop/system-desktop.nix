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
      xkb
      koreader
      wayland-tools
      pcmanfm-qt
      qbittorrent
      wl-kbptr
      yadisk
      tundra
      cleanup
    ];
  };
  flake.modules.homeManager.system-desktop = {
    imports = with inputs.self.modules.homeManager; [
      system-cli
      agents-desktop
      chats
      foot
      kitty
      fuzzel
      hyprland
      imv
      mpv
      obsidian
      gopass
      quickshell
      theme
      zathura
      zen-browser
      helium
      flameshot
      swaync
      syncthing
      foundryvtt
      udisks
      mime
      ssh
      portals
      cliphist
    ];
  };
}
