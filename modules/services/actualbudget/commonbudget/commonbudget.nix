{
  flake.modules.nixos.commonbudget =
    { config, ... }:
    {
      sops.secrets.commonbudget_actual_password = {
        restartUnits = [ "commonbudget.service" ];
      };

      sops.templates."commonbudget.env" = {
        content = ''
          ACTUAL_PASSWORD=${config.sops.placeholder.commonbudget_actual_password}
        '';
      };

      services.commonbudget = {
        enable = true;
        profile = "/nix/var/nix/profiles/commonbudget";
        port = 3001;
        environmentFile = config.sops.templates."commonbudget.env".path;
      };
    };
}

