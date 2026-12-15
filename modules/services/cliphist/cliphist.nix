{
  flake.modules.nixos.cliphist =
    {
      config,
      pkgs,
      ...
    }:
    let
      user = config.my.user;
    in
    {
      hjem.users.${user}.packages = with pkgs; [
        cliphist
        wl-clipboard
      ];
      systemd.user.services = {
        cliphist = {
          after = [ "graphical-session.target" ];
          partOf = [ "graphical-session.target" ];
          description = "Clipboard management daemon";
          serviceConfig = {
            ExecStart = "${pkgs.wl-clipboard}/bin/wl-paste --watch ${pkgs.cliphist}/bin/cliphist -max-dedupe-search 10 -max-items 500 store";
            Restart = "on-failure";
            Type = "simple";
          };
          wantedBy = [ "graphical-session.target" ];
        };
        cliphist-images = {
          after = [ "graphical-session.target" ];
          partOf = [ "graphical-session.target" ];
          description = "Clipboard management daemon";
          serviceConfig = {
            ExecStart = "${pkgs.wl-clipboard}/bin/wl-paste --type image --watch ${pkgs.cliphist}/bin/cliphist -max-dedupe-search 10 -max-items 500 store";
            Restart = "on-failure";
            Type = "simple";
          };
          wantedBy = [ "graphical-session.target" ];
        };
      };
    };
}
