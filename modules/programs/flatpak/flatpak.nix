{
  flake.modules.nixos.flatpak =
    { pkgs, ... }:
    {
      services.flatpak.enable = true;
      environment.systemPackages = with pkgs; [
        flatpak
      ];
    };
}
