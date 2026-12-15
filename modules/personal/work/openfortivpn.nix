{
  flake.modules.nixos.openfortivpn =
    { config, pkgs, ... }:
    let
      user = config.my.user;
    in
    {
      sops = {
        secrets.forti_host1 = {
          owner = user;
          group = "users";
        };
        secrets.forti_host2 = {
          owner = user;
          group = "users";
        };
        secrets.forti_user = {
          owner = user;
          group = "users";
        };
        secrets.forti_cert = {
          owner = user;
          group = "users";
        };
        templates.openfortivpn-config = {
          owner = user;
          group = "users";
          content = ''
            host = ${config.sops.placeholder.forti_host1}
            port=10443
            trusted-cert=${config.sops.placeholder.forti_cert}
            username=${config.sops.placeholder.forti_user}
          '';
        };
        templates.openfortivpn-config-res = {
          owner = user;
          group = "users";
          content = ''
            host = ${config.sops.placeholder.forti_host2}
            port=10443
            trusted-cert=${config.sops.placeholder.forti_cert}
            username=${config.sops.placeholder.forti_user}
          '';
        };
      };
      hjem.users.${user} = {
        packages = [ pkgs.openfortivpn ];
        xdg.config.files = {
          "openfortivpn/config".source = config.sops.templates.openfortivpn-config.path;
          "openfortivpn/config-res".source = config.sops.templates.openfortivpn-config-res.path;
        };
      };
    };
}
