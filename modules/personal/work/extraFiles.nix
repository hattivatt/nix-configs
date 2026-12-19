{
  flake.modules.nixos.work =
    { config, ... }:
    let
      user = config.my.user;
    in
    {
      sops = {
        secrets.sc_json = {
          owner = user;
          group = "users";
        };
        secrets.nu_tfenv = {
          owner = user;
          group = "users";
        };
        secrets."vcs/work_company_name" = {
          owner = user;
          group = "users";
        };
        secrets."vcs/work_user" = {
          owner = user;
          group = "users";
        };
        templates.work_jj = {
          owner = user;
          group = "users";
          content = ''
            --when.repositories = ["~/work/${
              config.sops.placeholder."vcs/work_company_name"
            }","~/Projects/work/${config.sops.placeholder."vcs/work_company_name"}"]
            [user]
            email = "${config.sops.placeholder."vcs/work_user"}@${
              config.sops.placeholder."vcs/work_company_name"
            }.com"
          '';
        };
      };
      hjem.users.${user} = {
        files = {
          "sbercloud.json".source = config.sops.secrets.sc_json.path;
          ".tfenv.nu".source = config.sops.secrets.nu_tfenv.path;
        };
        xdg.config.files = {
          "jj/conf.d/work.toml".source = config.sops.templates.work_jj.path;
          ".jira/.config.yml".source = ./jira-config.yml;
        };
      };
    };
}
