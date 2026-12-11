{
  flake.modules.nixos.cleanup =
    { pkgs, config, ... }:
    {
      hjem.users.${config.my.user} = {
        packages = with pkgs; [
          trash-cli
          local.downloads_clear
        ];
      };
      systemd.user.services = {
        downloads-clear = {
          description = "Daily downloads cleanup";
          serviceConfig = {
            Type = "oneshot";
            ExecStart = "${pkgs.local.downloads_clear}/bin/downloads_clear";
          };
        };
        trash-empty = {
          description = "Daily trash bin cleanup";
          serviceConfig = {
            Type = "oneshot";
            ExecStart = "${pkgs.trash-cli}/bin/trash-empty";
          };
        };
      };
      systemd.user.timers = {
        downloads-clear = {
          description = "Run cleanup downloads every day";
          timerConfig = {
            OnCalendar = "daily";
            Persistent = true;
            RandomizeDelaySec = "15m";
          };
          wantedBy = [ "timers.target" ];
        };
        trash-empty = {
          description = "Run cleanup trash every day";
          timerConfig = {
            OnCalendar = "daily";
            Persistent = true;
            RandomizeDelaySec = "15m";
          };
          wantedBy = [ "timers.target" ];
        };
      };
    };
}
