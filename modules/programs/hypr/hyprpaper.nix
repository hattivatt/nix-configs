{
  flake.modules.nixos.hyprpaper =
    {
      config,
      pkgs,
      ...
    }:
    let
      user = config.my.user;
    in
    {
      hjem.users.${user} = {
        packages = with pkgs; [
          hyprpaper
          local.change_wp
        ];
        xdg.config.files."hypr/hyprpaper.conf".text = ''
          splash = false
          wallpaper {
              monitor =
              path = ~/Pictures/wallpapers
              fit_mode = cover
              timeout = 600
              order = random-shuffle
          }
        '';
      };
      systemd.user.services = {
        hyprpaper = {
          after = [ "graphical-session.target" ];
          partOf = [ "graphical-session.target" ];
          description = "hyprpaper";
          serviceConfig = {
            ExecStart = "${pkgs.hyprpaper}/bin/hyprpaper";
            Restart = "always";
            RestartSec = 10;
          };
          wantedBy = [ "graphical-session.target" ];
        };
      };
    };
}
