{
  flake.modules.nixos.server-apps =
    { pkgs, ... }:
    {
      environment.systemPackages = with pkgs; [
        net-tools
      ];
    };
}
