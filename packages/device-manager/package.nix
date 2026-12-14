{ pkgs }:
pkgs.writeShellApplication {
  name = "device-manager";
  runtimeInputs = with pkgs; [
    bluez
    coreutils
    fuzzel
    gawk
    networkmanager
    udisks
  ];
  text = builtins.readFile ./device-manager.sh;
}
