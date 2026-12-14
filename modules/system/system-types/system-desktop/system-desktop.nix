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
      portals
      foundryvtt
      gopass
      helium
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
      quickshell
      theme
      zathura
      zen-browser
      flameshot
      swaync
      syncthing
      udisks
      mime
      ssh
      cliphist
    ];
  };
}
