{
  flake.modules.nixos.notmuch =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      user = config.my.user;
      email = config.my.accounts.email;
      accountsList = lib.attrValues email.accounts;
      primary = lib.findFirst (a: a.primary) (builtins.head accountsList) accountsList;
      others = lib.filter (a: a.address != primary.address) accountsList;
      ini = pkgs.formats.ini { };
      yaml = pkgs.formats.yaml { };
      forEachAccount = f: lib.mapAttrsToList f email.accounts;
    in
    {
      hjem.users.${user} = {
        packages = with pkgs; [
          notmuch
          notmuch-mailmover
          local.mailnotif
        ];
        xdg.config.files = {
          "notmuch/default/config".source = ini.generate "notmuch-config" {
            database.path = "${config.hjem.users.${user}.xdg.data.directory}/mails";
            maildir.synchronize_flags = true;
            new = {
              tags = "unread;inbox;new";
              ignore = ".uidvalidity;.mbsyncstate";
            };
            search = {
              exclude_tags = "deleted;spam";
            };
            user = {
              name = email.realName;
              primary_email = primary.address;
              other_email = lib.concatMapStringsSep ";" (a: a.address) others;
            };
          };
          "notmuch/default/hooks/pre-new".source = pkgs.writeShellScript "notmuch-pre-new" ''
            notmuch-mailmover || true
            mbsync -a || echo "mbsync failed, indexing anyway" >&2
          '';
          "notmuch/default/hooks/post-new".source = pkgs.writeShellScript "notmuch-post-new" ''
            afew --tag --new -C ~/.config/notmuch/default/config && { mailnotif; notmuch tag -new -- tag:new; }
          '';
          "notmuch-mailmover/config.yaml".source = yaml.generate "notmuch-mailmover.yaml" {
            maildir = "${config.hjem.users.${user}.xdg.data.directory}/mails";
            notmuch_config = "${config.hjem.users.${user}.xdg.config.directory}/notmuch/default/config";
            rename = true;
            rules =
              (forEachAccount (
                name: acc: {
                  query = "tag:trash and tag:${acc.tag}";
                  folder = "${name}/${acc.folders.trash}";
                  prefix = name;
                }
              ))
              ++ (forEachAccount (
                name: acc: {
                  query = "tag:keep and tag:${acc.tag} and not tag:trash";
                  folder = "${name}/Keep";
                  prefix = name;
                }
              ))
              ++ (forEachAccount (
                name: acc: {
                  query = "not tag:keep and not tag:trash and (path:${name}/Keep/** or path:${name}/${acc.folders.trash}/**)";
                  folder = "${name}/${acc.folders.inbox}";
                  prefix = name;
                }
              ));
          };
        };
      };
    };
}
