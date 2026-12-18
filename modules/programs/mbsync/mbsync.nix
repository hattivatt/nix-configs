{
  flake.modules.nixos.mbsync =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      user = config.my.user;
      home = config.users.users.${user}.home;
      email = config.my.accounts.email;
      mailDir = "${home}/${email.maildirBasePath}";
      renderAccounts = f: lib.concatStringsSep "\n\n" (lib.mapAttrsToList f email.accounts);
      renderPatterns =
        excludes:
        if excludes == [ ] then "*" else "* ${lib.concatMapStringsSep " " (f: "\"!${f}\"") excludes}";
    in
    {
      hjem.users.${user} = {
        packages = [ pkgs.isync ];
        xdg.config.files."isyncrc".text = renderAccounts (
          name: acc: ''
            IMAPAccount ${name}
            CertificateFile /etc/ssl/certs/ca-certificates.crt
            Host ${acc.imap.host}
            PassCmd "${acc.passwordCommand}"
            Port ${toString acc.imap.port}
            TLSType IMAPS
            User ${acc.userName}

            IMAPStore ${name}-remote
            Account ${name}

            MaildirStore ${name}-local
            Inbox ${mailDir}/${name}/${acc.folders.inbox}
            Path ${mailDir}/${name}/
            SubFolders Verbatim

            Channel ${name}
            Create Both
            Expunge Both
            Far :${name}-remote:
            Near :${name}-local:
            Patterns ${renderPatterns acc.excludeFolders}
            Remove None
            SyncState *
          ''
        );
      };
    };
}
