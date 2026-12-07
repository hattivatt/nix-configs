{

  flake.modules.nixos.networkmanager =
    { pkgs, ... }:
    {
      environment.systemPackages = with pkgs; [
        networkmanagerapplet
      ];
      networking.networkmanager.enable = true;
      networking.wireless.enable = true;
      networking.networkmanager.plugins = with pkgs; [
        networkmanager-openvpn
      ];
    };
}
