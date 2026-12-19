{
  flake.modules.nixos.networkmanager = {
    preservation.preserveAt."/persist".directories = [
      "/var/lib/NetworkManager"
      "/etc/NetworkManager/system-connections"
    ];
  };
}
