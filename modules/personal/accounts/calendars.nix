{
  flake.modules.nixos.accounts =
    { inputs, ... }:
    {
      my.accounts.calendar.basePath = ".local/share/calendars";
      my.accounts.calendar.accounts = {
        personal = {
          type = "caldav";
          url = "https://cloud.disroot.org";
          userName = "hattivatt";
          passwordCommand = "gopass cat Mails/disroot_cal";
          color = "#795aab";
        };
        russian_holidays = {
          url = "https://calendar.google.com/calendar/ical/ru.russian%23holiday%40group.v.calendar.google.com/public/basic.ics";
          color = "#4285f4";
        };
        vietnam_holidays = {
          url = "https://calendar.google.com/calendar/ical/ru.vietnamese%23holiday%40group.v.calendar.google.com/public/basic.ics";
          color = "#b39ddb";
        };
        malaysia_holidays = {
          url = "https://calendar.google.com/calendar/ical/ru.malaysia%23holiday%40group.v.calendar.google.com/public/basic.ics";
          color = "#08086b";
        };
        thai_holidays = {
          url = "https://calendar.google.com/calendar/ical/ru.th%23holiday%40group.v.calendar.google.com/public/basic.ics";
          color = "#7cb342";
        };
      };
      imports = [
        inputs.self.modules.nixos.khal
        inputs.self.modules.nixos.pimsync
      ];
    };
}
