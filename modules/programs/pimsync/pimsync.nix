{
  flake.modules.nixos.pimsync =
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
      contacts = config.my.accounts.contact;
      calendarsDir = "${home}/${calendars.basePath}";
      contactsDir = "${home}/${contacts.basePath}";
      renderAttrs = attrs: f: lib.concatStringsSep "\n" (lib.mapAttrsToList f attrs);
    in
    {
      hjem.users.${user} = {
        packages = [ pkgs.pimsync ];
        xdg.config.files."pimsync/pimsync.conf".text = ''
          ${renderAttrs calendars.accounts (
            name: acc: ''
              storage calendar-${name}-local {
              	type vdir/icalendar
              	fileext .ics
              	path ${calendarsDir}/${name}
              }
              storage calendar-${name}-remote {
              ${
                if acc.type == "http" then
                  ''
                    	type webcal
                    	url ${acc.url}
                    	collection_id ${acc.collection}
                  ''
                else
                  ''
                    	type caldav
                    	url ${acc.url}
                    	username ${acc.userName}
                    	password {
                    		cmd ${acc.passwordCommand}
                    	}
                  ''
              }}
              pair calendar-${name} {
              	storage_a calendar-${name}-local
              	storage_b calendar-${name}-remote
              	collection ${acc.collection}
              }
            ''
          )}

          ${renderAttrs contacts.accounts (
            name: acc: ''
              storage contacts-${name}-local {
              	type vdir/vcard
              	fileext .vcf
              	path ${contactsDir}/${name}
              }
              storage contacts-${name}-remote {
              	type carddav
              	url ${acc.url}
              	username ${acc.userName}
              	password {
              		cmd ${acc.passwordCommand}
              	}
              }
              pair contacts-${name} {
              	storage_a contacts-${name}-local
              	storage_b contacts-${name}-remote
              	collection ${acc.collection}
              }
            ''
          )}

          status_path ${home}/.local/share/pimsync/status
        '';
      };
      systemd.user.services.pimsync = {
        after = [
          "graphical-session.target"
          "network-online.target"
          "gopass-age-agent.service"
        ];
        wants = [ "gopass-age-agent.service" ];
        partOf = [ "graphical-session.target" ];
        serviceConfig = {
          ExecStart = "${pkgs.pimsync}/bin/pimsync daemon";
          Restart = "on-failure";
        };
        wantedBy = [ "graphical-session.target" ];
      };
    };
}
