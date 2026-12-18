{
  flake.modules.nixos.accounts =
    { lib, ... }:
    let
      inherit (lib) mkOption types;

      emailAccountType = types.submodule (
        { name, config, ... }:
        {
          options = {
            primary = mkOption {
              type = types.bool;
              default = false;
            };
            address = mkOption {
              type = types.str;
            };
            userName = mkOption {
              type = types.str;
              default = config.address;
            };
            realName = mkOption {
              type = types.nullOr types.str;
              default = null;
            };
            passwordCommand = mkOption {
              type = types.str;
            };
            folders = {
              inbox = mkOption {
                type = types.str;
                default = "INBOX";
              };
              drafts = mkOption {
                type = types.str;
                default = "Drafts";
              };
              sent = mkOption {
                type = types.str;
                default = "Sent";
              };
              trash = mkOption {
                type = types.str;
                default = "Trash";
              };
            };
            excludeFolders = mkOption {
              type = types.listOf types.str;
              default = [ ];
            };
            imap = {
              host = mkOption {
                type = types.str;
              };
              port = mkOption {
                type = types.port;
                default = 993;
              };
            };
            smtp = mkOption {
              default = null;
              type = types.nullOr (
                types.submodule {
                  options = {
                    host = mkOption {
                      type = types.str;
                    };
                    port = mkOption {
                      type = types.port;
                      default = 465;
                    };
                    startTls = mkOption {
                      type = types.bool;
                      default = false;
                    };
                  };
                }
              );
            };
            tag = mkOption {
              type = types.str;
              default = name;
            };
            extraTags = mkOption {
              type = types.listOf types.str;
              default = [ ];
            };
            queryMapName = mkOption {
              type = types.str;
              default = config.tag;
            };
          };
        }
      );

      calendarAccountType = types.submodule (
        { name, config, ... }:
        {
          options = {
            type = mkOption {
              type = types.enum [
                "caldav"
                "http"
              ];
              default = "http";
            };
            url = mkOption {
              type = types.str;
            };
            userName = mkOption {
              type = types.nullOr types.str;
              default = null;
            };
            passwordCommand = mkOption {
              type = types.nullOr types.str;
              default = null;
            };
            collection = mkOption {
              type = types.str;
              default = name;
            };
            color = mkOption {
              type = types.str;
            };
            readOnly = mkOption {
              type = types.bool;
              default = config.type == "http";
            };
          };
        }
      );

      contactAccountType = types.submodule (
        { name, ... }:
        {
          options = {
            url = mkOption {
              type = types.str;
            };
            userName = mkOption {
              type = types.str;
            };
            passwordCommand = mkOption {
              type = types.str;
            };
            collection = mkOption {
              type = types.str;
              default = name;
            };
          };
        }
      );
    in
    {
      options.my.accounts = {
        email = {
          maildirBasePath = mkOption {
            type = types.str;
            default = ".local/share/mails";
          };
          realName = mkOption {
            type = types.str;
          };
          accounts = mkOption {
            type = types.attrsOf emailAccountType;
            default = { };
          };
        };

        calendar = {
          basePath = mkOption {
            type = types.str;
            default = ".local/share/calendars";
          };
          accounts = mkOption {
            type = types.attrsOf calendarAccountType;
            default = { };
          };
        };

        contact = {
          basePath = mkOption {
            type = types.str;
            default = ".local/share/contacts";
          };
          accounts = mkOption {
            type = types.attrsOf contactAccountType;
            default = { };
          };
        };
      };
    };
}
