{
  flake.modules.nixos.khard =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      user = config.my.user;
      home = config.users.users.${user}.home;
      contacts = config.my.accounts.contact;
      contactsDir = "${home}/${contacts.basePath}";
      renderContacts = f: lib.concatStringsSep "\n" (lib.mapAttrsToList f contacts.accounts);
    in
    {
      hjem.users.${user} = {
        packages = with pkgs; [
          khard
          local.contacts
        ];
        xdg.config.files."khard/khard.conf".text = ''
          [addressbooks]
          ${renderContacts (
            name: _: ''
              [[${name}]]
              path = ${contactsDir}/${name}/*
              type = discover
            ''
          )}

          [general]
          default_action = list
        '';
      };
    };
}
