{
  flake.modules.homeManager.cleanup =
    { pkgs, ... }:
    {
      home.packages = with pkgs; [
        trash-cli
        local.downloads_clear
      ];
      systemd.user.services = {
        downloads-clear = {
          Unit.Description = "Daily downloads cleanup";
          Service = {
            Type = "oneshot";
            ExecStart = "${pkgs.local.downloads_clear}/bin/downloads_clear";
          };
        };
        trash-empty = {
          Unit.Description = "Daily trash bin cleanup";
          Service = {
            Type = "oneshot";
            ExecStart = "${pkgs.trash-cli}/bin/trash-empty";
          };
        };
      };
      systemd.user.timers = {
        downloads-clear = {
          Unit = {
            Description = "Run cleanup downloads every day";
          };
          Timer = {
            OnCalendar = "daily";
            Persistent = true;
            RandomizeDelaySec = "15m";
          };
          Install.WantedBy = [ "timers.target" ];
        };
        trash-empty = {
          Unit = {
            Description = "Run cleanup trash every day";
          };
          Timer = {
            OnCalendar = "daily";
            Persistent = true;
            RandomizeDelaySec = "15m";
          };
          Install.WantedBy = [ "timers.target" ];
        };
      };
    };
}
