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
        secrets."vcs/work_gitlab_token" = {
          owner = user;
          group = "users";
        };
        secrets."vcs/work_gitlab" = {
          owner = user;
          group = "users";
        };
        secrets."vcs/work_user" = {
          owner = user;
          group = "users";
        };
        secrets."vcs/work_name" = {
          owner = user;
          group = "users";
        };
        secrets."vcs/work_company_name" = {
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
        templates.git_content = {
          owner = user;
          group = "users";
          content = ''
            [user]
                email = ${config.sops.placeholder."vcs/work_user"}@${
                  config.sops.placeholder."vcs/work_company_name"
                }.com
                name = ${config.sops.placeholder."vcs/work_name"}
          '';
        };
        templates.git_include = {
          owner = user;
          group = "users";
          content = ''
            [includeIf "gitdir:work/${config.sops.placeholder."vcs/work_company_name"}/"]
                path = ${config.sops.templates.git_content.path}
            [credential "https://${config.sops.placeholder."vcs/work_gitlab"}"]
              username = "${config.sops.placeholder."vcs/work_user"}"
          '';
        };
      };
      hjem.users.${user} = {
        packages = with pkgs; [
          local.teleport16
          sofka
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
            tokenFile = config.sops.secrets."vcs/work_gitlab_token".path;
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
                const f = (if ("/home/hattivatt/.tfenv.nu" | path exists) { "/home/hattivatt/.tfenv.nu" } else { null })
                source $f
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
          include.path = config.sops.templates.git_include.path;
        }
      ];
      imports = [
        inputs.self.modules.nixos.openfortivpn
      ];
    };
}
