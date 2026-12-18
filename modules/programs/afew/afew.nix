{
  flake.modules.nixos.afew =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      user = config.my.user;
      email = config.my.accounts.email;
      renderFilters =
        filters:
        lib.concatStringsSep "\n" (
          lib.imap0 (i: f: ''
            [Filter.${toString i}]
            query = ${f.query}
            tags = ${f.tags}
          '') filters
        );
    in
    {
      hjem.users.${user} = {
        packages = [ pkgs.afew ];
        xdg.config.files."afew/config".text = ''
          [SpamFilter]
          [KillThreadsFilter]
          [ListMailsFilter]

          [FolderNameFilter]
          folder_explicit_list = Keep
          folder_lowercases = true
          maildir_separator = /

          ${renderFilters (
            (lib.mapAttrsToList (name: acc: {
              query = "path:${name}/**";
              tags = lib.concatMapStringsSep ";" (t: "+${t}") ([ acc.tag ] ++ acc.extraTags);
            }) email.accounts)
            ++ [
              {
                query = "from:atlassian@zvuk.com to:ops@sber-zvuk.com";
                tags = "+jira;-inbox;-new";
              }
              {
                query = "from:gitlab@zvuk.com to:ops-sc@zvuk.com";
                tags = "+trash;-inbox;-new";
              }
              {
                query = "from:support@cloud.ru or to:support@cloud.ru";
                tags = "+cloud;-inbox;-new";
              }
              {
                query = ''folder:"/^.*/Trash$/"'';
                tags = "+trash;-inbox;-new";
              }
            ]
          )}
        '';
      };
    };
}
