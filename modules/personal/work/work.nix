{
  flake.modules.nixos.work =
    {
      config,
      pkgs,
      inputs,
      ...
    }:
    let
      user = config.my.user;
    in
    {
      sops = {
        secrets."vcs/work_include" = {
          owner = user;
          group = "users";
        };
        secrets."vcs/work_content" = {
          owner = user;
          group = "users";
        };
        secrets.lazyjira_auth = {
          owner = user;
          group = "users";
        };
        secrets.tp_user = {
          owner = user;
          group = "users";
        };
        secrets.tp_proxy = {
          owner = user;
          group = "users";
        };
        secrets.vault_addr = {
          owner = user;
          group = "users";
        };
        secrets.jira_api_token = {
          owner = user;
          group = "users";
        };
        secrets.confluence_api_token = {
          owner = user;
          group = "users";
        };
        secrets.gitlab_token = {
          owner = user;
          group = "users";
        };

        templates.nushell-aliases = {
          owner = user;
          group = "users";
          content = ''
            alias tlog = tsh login --user=${config.sops.placeholder.tp_user} --proxy=${config.sops.placeholder.tp_proxy}:443
          '';
        };
      };
      hjem.users.${user} = {
        packages = with pkgs; [
          local.teleport16
          local.sofka
          local.lazyjira
          local.vaultsearch
          fluxcd
          kubernetes-helm
          kubectl
          tenv
          vault-bin
          (local.jira-cli.override {
            tokenFile = config.sops.secrets.jira_api_token.path;
          })
          (local.glab.override {
            tokenFile = config.sops.secrets.gitlab_token.path;
            gitlabHost = "gitlab.zvq.me";
          })
          (local.confluence-cli.override {
            tokenFile = config.sops.secrets.confluence_api_token.path;
            server = "https://confluence.zvq.me";
          })
        ];
        xdg.config.files = {
          "nushell/autoload/work.nu".text = ''
            alias vlog = vault login -method=oidc role='default_user'
            alias wcn = sudo openfortivpn --config /home/hattivatt/.config/openfortivpn/config --saml-login --pppd-use-peerdns=1
            alias wcnr = sudo openfortivpn --config /home/hattivatt/.config/openfortivpn/config-res --saml-login --pppd-use-peerdns=1
            $env.VAULT_ADDR = (open ${config.sops.secrets.vault_addr.path} | str trim)
            def --env st [] {
                source /home/hattivatt/.tfenv.nu
            }
            source ${config.sops.templates.nushell-aliases.path}
          '';
          "lazyjira/auth.json".source = config.sops.secrets.lazyjira_auth.path;
        };
      };
      environment.sessionVariables = {
        VAULT_SKIP_VERIFY = "true";
      };
      programs.git.config = [
        {
          include.path = config.sops.secrets."vcs/work_include".path;
        }
      ];
      imports = [
        inputs.self.modules.nixos.openfortivpn
      ];
    };
}
