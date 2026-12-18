{
  flake.modules.nixos.khal =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      user = config.my.user;
      home = config.users.users.${user}.home;
      calendars = config.my.accounts.calendar;
      calendarsDir = "${home}/${calendars.basePath}";
      renderCalendars = f: lib.concatStringsSep "\n" (lib.mapAttrsToList f calendars.accounts);
    in
    {
      hjem.users.${user} = {
        packages = with pkgs; [
          khal
          local.calnotif
        ];
        xdg.config.files."khal/config".text = ''
          [calendars]
          ${renderCalendars (
            name: acc: ''
              [[${name}]]
              path = ${calendarsDir}/${name}/*
              ${lib.optionalString acc.readOnly "readonly = True\n"}color = '${acc.color}'
              priority = 10
              type = discover
            ''
          )}

          [locale]
          dateformat = %x
          datetimeformat = %c
          firstweekday = 0
          longdateformat = %x
          longdatetimeformat = %c
          timeformat = %X
          unicode_symbols = true
          weeknumbers = off
        '';
      };
      systemd.user.services.calnotif = {
        description = "Notifications for events from khal";
        serviceConfig = {
          Type = "oneshot";
          ExecStart = "${pkgs.local.calnotif}/bin/calnotif";
        };
      };
      systemd.user.timers.calnotif = {
        description = "Run calnotif script every minute";
        requires = [ "calnotif.service" ];
        timerConfig = {
          OnCalendar = "*:*:00";
          AccuracySec = "1s";
          Unit = "calnotif.service";
          Persistent = true;
        };
        wantedBy = [ "timers.target" ];
      };
    };
}
