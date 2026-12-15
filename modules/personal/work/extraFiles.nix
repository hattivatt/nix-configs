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
        secrets."vcs/work_jj" = {
          owner = user;
          group = "users";
        };
      };
      hjem.users.${user} = {
        files = {
          "sbercloud.json".source = config.sops.secrets.sc_json.path;
          ".tfenv.nu".source = config.sops.secrets.nu_tfenv.path;
        };
        xdg.config.files = {
          "jj/conf.d/work.toml".source = config.sops.secrets."vcs/work_jj".path;
          ".jira/.config.yml".source = ./jira-config.yml;
        };
      };
    };
}
