{
  flake.modules.homeManager.work =
    {
      config,
      pkgs,
      inputs,
      ...
    }:
    {
      sops = {
        secrets."vcs/work_include" = { };
        secrets."vcs/work_content" = { };
        secrets.lazyjira_auth = { };
        secrets.tp_user = { };
        secrets.tp_proxy = { };
        secrets.vault_addr = { };
        secrets.jira_api_token = { };
        secrets.confluence_api_token = { };
        secrets.gitlab_token = { };

        templates.nushell-aliases = {
          content = ''
            alias tlog = tsh login --user=${config.sops.placeholder.tp_user} --proxy=${config.sops.placeholder.tp_proxy}:443
          '';
        };
      };
      home.packages = with pkgs; [
        local.teleport16
        local.sofka
        local.lazyjira
        local.vaultsearch
        openfortivpn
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
      home.shellAliases = {
        vlog = "vault login -method=oidc role='default_user'";
        wcn = "sudo openfortivpn --config /home/hattivatt/.config/openfortivpn/config --saml-login --pppd-use-peerdns=1";
        wcnr = "sudo openfortivpn --config /home/hattivatt/.config/openfortivpn/config-res --saml-login --pppd-use-peerdns=1";
      };
      home.sessionVariables = {
        VAULT_SKIP_VERIFY = "true";
      };
      programs.nushell = {
        enable = true;
        environmentVariables = {
          VAULT_SKIP_VERIFY = "true";
        };
        extraEnv = ''
          $env.VAULT_ADDR = (open ${config.sops.secrets.vault_addr.path} | str trim)
        '';
        extraConfig = ''
          # Functions
          def --env st [] {
              source /home/hattivatt/.tfenv.nu
          }
          source ${config.sops.templates.nushell-aliases.path}
        '';
      };
      programs.git = {
        includes = [
          { path = config.sops.secrets."vcs/work_include".path; }
        ];
      };
      xdg.configFile = {
        "lazyjira/auth.json".source =
          config.lib.file.mkOutOfStoreSymlink config.sops.secrets.lazyjira_auth.path;
      };
      imports = [
        inputs.self.modules.homeManager.openfortivpn
      ];
    };
}
