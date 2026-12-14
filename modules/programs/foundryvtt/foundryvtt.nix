{
  flake.modules.nixos.foundryvtt =
    { config, ... }:
    let
      user = config.my.user;
    in
    {
      sops.secrets."foundry_secrets" = {
        owner = user;
        group = "users";
      };
      hjem.users.${user}.xdg.data.files = {
        "FoundryVTT/docker/v13/secrets.json".source = config.sops.secrets."foundry_secrets".path;
        "FoundryVTT/docker/v13/compose.yml".text = ''
          ---
          secrets:
            config_json:
              file: secrets.json
          services:
            foundry:
              image: ghcr.io/felddy/foundryvtt:13
              hostname: myf
              volumes:
                - type: bind
                  source: /home/hattivatt/.local/share/FoundryVTT/common
                  target: /common
                - type: bind
                  source: /home/hattivatt/.local/share/FoundryVTT/v13
                  target: /data
              environment:
                - FOUNDRY_TELEMETRY=true
              ports:
                - target: 30000
                  published: 30000
                  protocol: tcp
              secrets:
                - source: config_json
                  target: config.json
        '';
        "FoundryVTT/docker/v14/secrets.json".source = config.sops.secrets."foundry_secrets".path;
        "FoundryVTT/docker/v14/compose.yml".text = ''
          ---
          secrets:
            config_json:
              file: secrets.json
          services:
            foundry:
              image: ghcr.io/felddy/foundryvtt:14
              hostname: myf
              restart: always
              volumes:
                - type: bind
                  source: /home/hattivatt/.local/share/FoundryVTT/common
                  target: /common
                - type: bind
                  source: /home/hattivatt/.local/share/FoundryVTT/v14
                  target: /data
              environment:
                - FOUNDRY_TELEMETRY=true
              ports:
                - target: 30000
                  published: 30000
                  protocol: tcp
              secrets:
                - source: config_json
                  target: config.json
        '';
      };
    };
}
