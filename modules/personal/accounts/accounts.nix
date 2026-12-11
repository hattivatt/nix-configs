{
  flake.modules.homeManager.accounts =
    { inputs, pkgs, ... }:
    {
      home.packages = with pkgs; [
        local.calnotif
        local.contacts
      ];
      accounts.email.maildirBasePath = ".local/share/mails";
      programs = {
        khal.enable = true;
        pimsync.enable = true;
        khard.enable = true;
        w3m.enable = true;
        mbsync = {
          enable = true;
        };
        msmtp.enable = true;
      };
      systemd.user.services = {
        calnotif = {
          Unit.Description = "Notifications for events from khal";
          Service = {
            Type = "oneshot";
            ExecStart = "${pkgs.local.calnotif}/bin/calnotif";
          };
        };
        pimsync = {
          Unit = {
            After = [
              "graphical-session.target"
              "network-online.target"
              "gopass-age-agent.service"
            ];
            Wants = [ "gopass-age-agent.service" ];
            PartOf = [ "graphical-session.target" ];
          };
          Service = {
            ExecStart = "${pkgs.pimsync}/bin/pimsync daemon";
            Restart = "on-failure";
          };
          Install.WantedBy = [ "graphical-session.target" ];
        };
      };
      systemd.user.timers = {
        calnotif = {
          Unit = {
            Description = "Run calnotif script every minute";
            Requires = "calnotif.service";
          };
          Timer = {
            OnCalendar = "*:*:00";
            AccuracySec = "1s";
            Unit = "calnotif.service";
            Persistent = true;
          };
          Install.WantedBy = [ "timers.target" ];
        };
      };
      imports = [
        inputs.self.modules.homeManager.calendars
        inputs.self.modules.homeManager.contacts
        inputs.self.modules.homeManager.aerc
        inputs.self.modules.homeManager.afew
        inputs.self.modules.homeManager.notmuch
      ];
    };
}
