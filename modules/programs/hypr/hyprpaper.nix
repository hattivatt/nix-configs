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
        change_wp = {
          description = "Change wallpaper script";
          serviceConfig = {
            Type = "oneshot";
            ExecStart = "${pkgs.local.change_wp}/bin/change_wp";
          };
        };
      };
      systemd.user.timers = {
        change_wp = {
          description = "Run change_wp script every 10 minutes";
          requires = [ "change_wp.service" ];
          timerConfig = {
            OnCalendar = "*:0/10";
            Unit = "change_wp.service";
          };
          wantedBy = [ "timers.target" ];
        };
      };
    };
}
