{
  flake.modules.nixos.kdeconnect = {
    programs.kdeconnect = {
      enable = true;
      openFirewall = true;
    };
  };
}
