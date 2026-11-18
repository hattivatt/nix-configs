{
  flake.modules.nixos.commonbudget =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      cfg = config.services.commonbudget;

      runtime = if cfg.profile == null then cfg.package else cfg.profile;

      absoluteStateDir = lib.hasPrefix "/" (toString cfg.stateDir);

      stateDir = if absoluteStateDir then toString cfg.stateDir else "/var/lib/${cfg.stateDir}";

      serviceEnv = {
        NODE_ENV = "production";
        HOST = cfg.host;
        PORT = toString cfg.port;
        COMMONBUDGET_STATE_DIR = stateDir;
        ACTUAL_SERVER_URL = cfg.actualServerUrl;
        HOME = stateDir;
      }
      // lib.optionalAttrs (cfg.configFile != null) {
        COMMONBUDGET_CONFIG = toString cfg.configFile;
      }
      // cfg.extraEnvironment;

      hardening = {
        NoNewPrivileges = true;
        ProtectSystem = "strict";
        PrivateTmp = true;
        PrivateDevices = true;
        PrivateIPC = true;
        ProtectHostname = true;
        ProtectClock = true;
        ProtectKernelTunables = true;
        ProtectKernelLogs = true;
        ProtectControlGroups = true;
        LockPersonality = true;
        RestrictSUIDSGID = true;
        ProtectHome = true;
        ProtectProc = "invisible";
        ProcSubset = "pid";
        RestrictRealtime = true;
        SystemCallArchitectures = "native";
        RestrictNamespaces = true;
        RemoveIPC = true;
        CapabilityBoundingSet = "";
        AmbientCapabilities = "";
        ProtectKernelModules = true;
        RestrictAddressFamilies = [
          "AF_INET"
          "AF_INET6"
          "AF_UNIX"
        ];
        SystemCallFilter = [
          "@system-service"
          "~@privileged"
          "~@resources"
        ];
      };

      stateDirectory = lib.optionalAttrs (!absoluteStateDir) {
        StateDirectory = cfg.stateDir;
        StateDirectoryMode = "0750";
      };

      serviceCommon = {
        User = cfg.user;
        Group = cfg.group;
        WorkingDirectory = stateDir;
        EnvironmentFile = cfg.environmentFile;
        ReadWritePaths = lib.optional absoluteStateDir stateDir;
      }
      // stateDirectory;

      actualUnits = lib.optional (config.services.actual.enable or false) "actual.service";
    in
    {
      options.services.commonbudget = {
        enable = lib.mkEnableOption "commonbudget, a read-only multi-currency report layer over Actual Budget";

        package = lib.mkOption {
          type = lib.types.package;
          description = ''
            The commonbudget package. Set by the flake's `nixosModules.commonbudget`;
            ignored while {option}`profile` is set.
          '';
        };

        profile = lib.mkOption {
          type = lib.types.nullOr lib.types.str;
          default = null;
          example = "/nix/var/nix/profiles/commonbudget";
          description = ''
            Nix profile the units run commonbudget from instead of
            {option}`package`. A release is then deployed by switching the profile
            and restarting {command}`commonbudget.service` (deploy-rs) without a
            NixOS rebuild, and {option}`package` is never evaluated. The profile
            must exist before the units start, so run the first deploy first.
          '';
        };

        host = lib.mkOption {
          type = lib.types.str;
          default = "127.0.0.1";
          description = "Address the web interface binds to (passed as {env}`HOST`).";
        };

        port = lib.mkOption {
          type = lib.types.port;
          default = 3230;
          description = "TCP port the web interface listens on (passed as {env}`PORT`).";
        };

        stateDir = lib.mkOption {
          type = lib.types.str;
          default = "commonbudget";
          description = ''
            Directory holding the rebuilt {file}`ledger.sqlite`, the Actual cache,
            the rate cache and {file}`overrides.json`. Either an absolute path or a
            directory name below {file}`/var/lib`.
          '';
        };

        actualServerUrl = lib.mkOption {
          type = lib.types.str;
          default = "http://127.0.0.1:3000";
          description = "URL of the Actual Budget server (passed as {env}`ACTUAL_SERVER_URL`).";
        };

        environmentFile = lib.mkOption {
          type = lib.types.path;
          example = "/run/secrets/commonbudget.env";
          description = ''
            {env}`EnvironmentFile` holding `ACTUAL_PASSWORD=...`. Prefer a
            `sops.templates` file, e.g. `config.sops.templates."commonbudget.env".path`.
            systemd gives it precedence over {option}`extraEnvironment`.
          '';
        };

        configFile = lib.mkOption {
          type = lib.types.nullOr lib.types.path;
          default = null;
          description = ''
            JSON config replacing the packaged {file}`config/default.json`
            (passed as {env}`COMMONBUDGET_CONFIG`). The file must be readable by
            {option}`user`.
          '';
        };

        syncOnCalendar = lib.mkOption {
          type = lib.types.str;
          default = "*:0/30";
          example = "*:0/15";
          description = "`OnCalendar=` expression of {command}`commonbudget-sync.timer`.";
        };

        openFirewall = lib.mkOption {
          type = lib.types.bool;
          default = false;
          description = "Open {option}`port` in the firewall.";
        };

        extraEnvironment = lib.mkOption {
          type = lib.types.attrsOf lib.types.str;
          default = { };
          description = "Extra non-secret environment variables for both units.";
        };

        user = lib.mkOption {
          type = lib.types.str;
          default = "commonbudget";
          description = "User account under which commonbudget runs.";
        };

        group = lib.mkOption {
          type = lib.types.str;
          default = "commonbudget";
          description = "Group account under which commonbudget runs.";
        };
      };

      config = lib.mkIf cfg.enable {
        assertions = [
          {
            assertion = cfg.profile == null || lib.hasPrefix "/" cfg.profile;
            message = "services.commonbudget.profile must be an absolute path";
          }
        ];

        systemd.tmpfiles.settings."10-commonbudget" = lib.optionalAttrs absoluteStateDir {
          ${stateDir}.d = {
            inherit (cfg) user group;
            mode = "0750";
          };
        };

        systemd.services = {
          commonbudget = {
            description = "commonbudget — multi-currency reports over Actual Budget";
            after = [ "network.target" ] ++ actualUnits;
            wants = actualUnits;
            wantedBy = [ "multi-user.target" ];

            environment = serviceEnv;

            serviceConfig =
              hardening
              // serviceCommon
              // {
                Type = "simple";
                ExecStart = "${runtime}/bin/commonbudget serve";
                Restart = "on-failure";
                RestartSec = "5s";
              };
          };

          commonbudget-sync = {
            description = "commonbudget — pull Actual Budget files and rebuild the ledger (oneshot)";
            after = [ "network-online.target" ] ++ actualUnits;
            wants = [ "network-online.target" ] ++ actualUnits;

            environment = serviceEnv;

            serviceConfig =
              hardening
              // serviceCommon
              // {
                Type = "oneshot";
                ExecStart = "${runtime}/bin/commonbudget sync";
              };
          };
        };

        systemd.timers.commonbudget-sync = {
          description = "commonbudget — scheduled sync from Actual Budget";
          wantedBy = [ "timers.target" ];
          timerConfig = {
            Unit = "commonbudget-sync.service";
            OnCalendar = cfg.syncOnCalendar;
            OnBootSec = "2min";
            Persistent = true;
            RandomizedDelaySec = "30s";
          };
        };

        networking.firewall = lib.mkIf cfg.openFirewall {
          allowedTCPPorts = [ cfg.port ];
        };

        users.users = lib.mkIf (cfg.user == "commonbudget") {
          commonbudget = {
            isSystemUser = true;
            group = cfg.group;
            home = stateDir;
            description = "commonbudget service account";
          };
        };

        users.groups = lib.mkIf (cfg.group == "commonbudget") {
          commonbudget = { };
        };
      };
    };
}
