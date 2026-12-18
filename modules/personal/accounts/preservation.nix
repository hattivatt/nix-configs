{
  flake.modules.nixos.accounts =
    { config, ... }:
    {
      preservation.preserveAt."/persist".users.${config.my.user}.directories = [
        ".local/share/calendars"
        ".local/share/contacts"
        ".local/share/mails"
        ".local/share/pimsync"
      ];
    };
}
