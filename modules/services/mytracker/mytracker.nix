{
  flake.modules.nixos.mytracker =
    { config, ... }:
    {
      sops.secrets = {
        mytracker_token = {
          restartUnits = [ "mytracker.service" ];
        };
        mytracker_password = {
          restartUnits = [ "mytracker.service" ];
        };
      };

      services.mytracker = {
        enable = true;
        profile = "/nix/var/nix/profiles/mytracker";
        port = 8787;
        tokenFile = config.sops.secrets.mytracker_token.path;
        gadgetbridgeDb = "/var/lib/gadgetbridge-export/Gadgetbridge.db";
        dashboardPasswordFile = config.sops.secrets.mytracker_password.path;
      };
    };
}
