let
  mkOpencode =
    pkgs:
    let
      opencode2 = pkgs.llm-agents.opencode2;
    in
    pkgs.runCommand "opencode-${opencode2.version}"
      {
        meta = opencode2.meta // {
          mainProgram = "opencode";
        };
      }
      ''
        mkdir -p "$out/bin"
        ln -s ${opencode2}/bin/opencode2 "$out/bin/opencode"
      '';

  mkT3code =
    pkgs:
    pkgs.llm-agents.t3code.override {
      providerPackages = [ ];
      t3code-unwrapped = pkgs.llm-agents.t3code.unwrapped.overrideAttrs (old: {
        preBuild = (old.preBuild or "") + ''
          cp .env.example .env
        '';
      });
    };
in
{
  flake.modules.nixos.agents =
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
      nixpkgs.overlays = [ inputs.llm-agents.overlays.shared-nixpkgs ];
      nix.settings = {
        extra-substituters = [ "https://cache.numtide.com" ];
        extra-trusted-public-keys = [
          "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
        ];
      };
      sops = {
        secrets."agents/opencode" = {
          owner = user;
          group = "users";
        };
      };
      environment.sessionVariables = {
        PI_CODING_AGENT_DIR = "${config.hjem.users.${user}.xdg.config.directory}/pi/agent";
        CLAUDE_CONFIG_DIR = "${config.hjem.users.${user}.xdg.config.directory}/claude";
      };
      hjem.users.${user} = {
        packages = with pkgs; [
          (mkOpencode pkgs)
          (local.pi.override {
            tokenFile = config.sops.secrets."agents/opencode".path;
          })
          (mkT3code pkgs)
          (local.autolith.override {
            tokenFile = config.sops.secrets."agents/opencode".path;
          })
          llm-agents.claude-code
          llm-agents.antigravity-cli
        ];
        files = {
          ".config/opencode/AGENTS.md".source = ./common/AGENTS.md;
          ".config/pi/agent/AGENTS.md".source = ./common/AGENTS.md;
          ".gemini/AGENTS.md".source = ./common/AGENTS.md;
        };
        xdg.config.files = {
          "nushell/autoload/agents.nu".text = "";
        };
      };
    };
  flake.modules.nixos.agents-desktop =
    {
      inputs,
      pkgs,
      config,
      ...
    }:
    let
      user = config.my.user;
    in
    {
      imports = with inputs.self.modules.nixos; [
        agents
      ];
      hjem.users.${user}.packages = [
        (mkT3code pkgs).desktop
      ];
    };
  flake.modules.nixos.agents-server =
    {
      inputs,
      config,
      lib,
      pkgs,
      ...
    }:
    let
      user = config.my.user;
    in
    {
      imports = with inputs.self.modules.nixos; [
        agents
      ];
      sops = {
        secrets."gh_token" = {
          owner = user;
          group = "users";
        };
        templates."t3code.env" = {
          owner = user;
          group = "users";
          content = ''
            OPENCODE_API_KEY=${config.sops.placeholder."agents/opencode"}
            GH_TOKEN=${config.sops.placeholder."gh_token"}
          '';
        };
      };
      systemd.user.services.t3code = {
        description = "T3 Code server";
        after = [ "network-online.target" ];
        wants = [ "network-online.target" ];
        serviceConfig = {
          ExecStart = "${mkT3code pkgs}/bin/t3 serve";
          EnvironmentFile = config.sops.templates."t3code.env".path;
          Restart = "on-failure";
          RestartSec = 5;
          Environment = [
            "T3CODE_CLOUDFLARED_PATH=${lib.getExe pkgs.cloudflared}"
            (
              "PATH="
              + lib.makeBinPath [
                pkgs.coreutils
                pkgs.git
                (mkOpencode pkgs)
                (pkgs.local.pi.override {
                  tokenFile = config.sops.secrets."agents/opencode".path;
                })
              ]
              + ":${config.hjem.users.${user}.directory}/.nix-profile/bin"
              + ":/etc/profiles/per-user/${user}/bin"
              + ":/run/current-system/sw/bin"
            )
          ];
        };
        wantedBy = [ "default.target" ];
      };
    };
}
