{
  flake.modules.nixos.mytracker =
    { config
    , lib
    , pkgs
    , ...
    }:
    let
      cfg = config.services.mytracker;

      runtime = if cfg.profile == null then cfg.package else cfg.profile;

      stateDir = "/var/lib/mytracker";

      usdaDatasets = [
        "FoodData_Central_sr_legacy_food_csv_2018-04.zip"
        "FoodData_Central_survey_food_csv_2024-10-31.zip"
      ];

      importUsda = pkgs.writeShellScript "mytracker-import-usda" ''
        set -eu
        marker="${stateDir}/usda-imported"
        [ -e "$marker" ] && exit 0
        tmp=$(mktemp -d)
        trap 'rm -rf "$tmp"' EXIT
        for name in ${lib.escapeShellArgs usdaDatasets}; do
          ${lib.getExe pkgs.curl} -fsSL -o "$tmp/$name" "https://fdc.nal.usda.gov/fdc-datasets/$name"
          ${runtime}/bin/mytracker import-usda "$tmp/$name"
        done
        touch "$marker"
      '';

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
        ProtectKernelModules = true;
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
    in
    {
      options.services.mytracker = {
        enable = lib.mkEnableOption "mytracker, a personal calorie tracker with an MCP interface";

        package = lib.mkPackageOption pkgs [ "local" "mytracker" ] { };

        profile = lib.mkOption {
          type = lib.types.nullOr lib.types.str;
          default = null;
          example = "/nix/var/nix/profiles/mytracker";
          description = ''
            Nix profile the service runs mytracker from instead of
            {option}`package`, so a release is deployed by switching the
            profile with deploy-rs, without a NixOS rebuild. The profile must
            exist before the unit starts. `null` uses {option}`package`.
          '';
        };

        host = lib.mkOption {
          type = lib.types.str;
          default = "127.0.0.1";
        };

        port = lib.mkOption {
          type = lib.types.port;
          default = 8787;
        };

        allowedHosts = lib.mkOption {
          type = lib.types.listOf lib.types.str;
          default = [ ];
          description = "Host header values accepted by DNS rebinding protection; empty disables the check.";
        };

        tokenFile = lib.mkOption {
          type = lib.types.str;
          description = "File with the bearer token MCP clients must send.";
        };

        dashboardPasswordFile = lib.mkOption {
          type = lib.types.nullOr lib.types.str;
          default = null;
          description = ''
            File with the password for the web dashboard at `/dashboard`.
            `null` disables the dashboard.
          '';
        };

        importUsda = lib.mkOption {
          type = lib.types.bool;
          default = true;
          description = "Download and import USDA FoodData Central once, before the first start.";
        };

        gadgetbridgeDb = lib.mkOption {
          type = lib.types.nullOr lib.types.str;
          default = null;
          example = "/var/lib/gadgetbridge-export/Gadgetbridge.db";
          description = ''
            Gadgetbridge export database to import activity, sleep and workouts
            from. The running server re-imports it whenever the file changes,
            and the service gets read access to its directory. `null` disables
            the import.
          '';
        };

        user = lib.mkOption {
          type = lib.types.str;
          default = "mytracker";
        };

        group = lib.mkOption {
          type = lib.types.str;
          default = "mytracker";
        };
      };

      config = lib.mkIf cfg.enable {
        assertions = [
          {
            assertion = cfg.profile == null || lib.hasPrefix "/" cfg.profile;
            message = "services.mytracker.profile must be an absolute path";
          }
          {
            assertion = cfg.gadgetbridgeDb == null || lib.hasPrefix "/" cfg.gadgetbridgeDb;
            message = "services.mytracker.gadgetbridgeDb must be an absolute path";
          }
        ];

        systemd.services.mytracker = {
          description = "mytracker — personal calorie tracker MCP server";
          after = [ "network-online.target" ];
          wants = [ "network-online.target" ];
          wantedBy = [ "multi-user.target" ];
          environment = {
            MYTRACKER_HOST = cfg.host;
            MYTRACKER_PORT = toString cfg.port;
            HOME = stateDir;
          }
          // lib.optionalAttrs (cfg.gadgetbridgeDb != null) {
            MYTRACKER_GADGETBRIDGE_DB = cfg.gadgetbridgeDb;
          };
          serviceConfig = hardening // {
            Type = "simple";
            User = cfg.user;
            Group = cfg.group;
            StateDirectory = "mytracker";
            StateDirectoryMode = "0750";
            WorkingDirectory = stateDir;
            ReadOnlyPaths = lib.optional (cfg.gadgetbridgeDb != null) (builtins.dirOf cfg.gadgetbridgeDb);
            LoadCredential = [
              "token:${cfg.tokenFile}"
            ]
            ++ lib.optional
              (
                cfg.dashboardPasswordFile != null
              ) "dashboard-password:${cfg.dashboardPasswordFile}";
            ExecStartPre = lib.optional cfg.importUsda importUsda;
            TimeoutStartSec = "10min";
            ExecStart = lib.escapeShellArgs (
              [
                "${runtime}/bin/mytracker"
                "serve"
              ]
              ++ lib.concatMap
                (h: [
                  "--allowed-host"
                  h
                ])
                cfg.allowedHosts
            );
            Restart = "on-failure";
            RestartSec = "5s";
          };
        };

        users.users = lib.mkIf (cfg.user == "mytracker") {
          mytracker = {
            isSystemUser = true;
            group = cfg.group;
            home = stateDir;
            description = "mytracker service account";
          };
        };

        users.groups = lib.mkIf (cfg.group == "mytracker") {
          mytracker = { };
        };
      };
    };
}
