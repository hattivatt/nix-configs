{
  flake.modules.nixos.msmtp =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      user = config.my.user;
      smtpAccounts = lib.filterAttrs (_: acc: acc.smtp != null) config.my.accounts.email.accounts;
      renderAccounts = f: lib.concatStringsSep "\n\n" (lib.mapAttrsToList f smtpAccounts);
    in
    {
      hjem.users.${user} = {
        packages = [ pkgs.msmtp ];
        xdg.config.files."msmtp/config".text = renderAccounts (
          name: acc:
          ''
            account ${name}
            auth on
            from ${acc.address}
            host ${acc.smtp.host}
            passwordeval ${acc.passwordCommand}
            port ${toString acc.smtp.port}
            tls on
            tls_starttls ${if acc.smtp.startTls then "on" else "off"}
            tls_trust_file /etc/ssl/certs/ca-certificates.crt
            user ${acc.userName}
          ''
          + lib.optionalString acc.primary "account default : ${name}\n"
        );
      };
    };
}
