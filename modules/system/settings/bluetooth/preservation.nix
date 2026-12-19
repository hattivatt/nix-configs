{
  flake.modules.nixos.bluetooth = {
    preservation.preserveAt."/persist".directories = [
      "/var/lib/bluetooth"
    ];
  };
}
