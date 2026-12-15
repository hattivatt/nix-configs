{
  flake.modules.nixos.udisks =
    {
      config,
      pkgs,
      ...
    }:
    let
      user = config.my.user;
      yaml = pkgs.formats.yaml { };
    in
    {
      services.udisks2.enable = true;
      hjem.users.${user} = {
        packages = [ pkgs.udiskie ];
        xdg.config.files."udiskie/config.yml".source = yaml.generate "udiskie.yml" {
          program_options = {
            automount = true;
            notify = true;
            tray = "auto";
          };
        };
      };
      systemd.user.services.udiskie = {
        after = [
          "graphical-session.target"
        ];
        partOf = [ "graphical-session.target" ];
        description = "udiskie mount daemon";
        serviceConfig.ExecStart = "${pkgs.udiskie}/bin/udiskie";
        wantedBy = [ "graphical-session.target" ];
      };
    };
}
