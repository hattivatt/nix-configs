{
  flake.modules.nixos.quickshell =
    {
      pkgs,
      config,
      ...
    }:
    {
      hjem.users.${config.my.user} = {
        packages = with pkgs; [
          quickshell
          local.phone_battery
        ];
        xdg.config.files."quickshell/main".source = ./configs;
      };
      systemd.user.services.quickshell = {
        after = [ "graphical-session.target" ];
        description = "quickshell";
        partOf = [ "graphical-session.target" ];
        serviceConfig = {
          ExecStart = "${pkgs.quickshell}/bin/quickshell --config main";
          Restart = "on-failure";
        };
        wantedBy = [ "graphical-session.target" ];
      };
    };
}
