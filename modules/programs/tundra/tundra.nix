{
  flake.modules.nixos.tundra =
    { pkgs, ... }:
    {
      systemd.user.services = {
        tundra = {
          description = "Tundra daemon";
          after = [ "network.target" ];
          wantedBy = [ "default.target" ];
          serviceConfig = {
            Type = "simple";
            RestartSec = 5;
            ExecStart = "${pkgs.flatpak}/bin/flatpak run moe.tundra.Tundra daemon";
            Restart = "on-failure";
          };
        };
      };
    };
}
