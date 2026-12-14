{
  flake.modules.nixos.gopass =
    { pkgs, config, ... }:
    let
      kv = pkgs.formats.keyValue { };
      user = config.my.user;
    in
    {
      sops.secrets.gopass-keyring = {
        sopsFile = (builtins.dirOf config.sops.defaultSopsFile) + "/keyring.sops";
        format = "binary";
        mode = "0400";
        path = "${config.hjem.users.${user}.xdg.config.directory}/gopass/age/identities";
        owner = user;
        group = "users";
      };
      hjem.users.${user} = {
        packages = with pkgs; [
          local.gopass
          (pkgs.symlinkJoin {
            name = "gopass-jsonapi-no-pass-store-dir";
            paths = [ pkgs.gopass-jsonapi ];
            nativeBuildInputs = [ pkgs.makeWrapper ];

            postBuild = ''
              wrapProgram $out/bin/gopass-jsonapi \
                --unset PASSWORD_STORE_DIR
            '';
          })
          tessen
          git-credential-gopass
          pinentry-qt
        ];
        xdg.config.files = {
          "tessen/config".source = kv.generate "config" {
            pass_backend = ''"gopass"'';
            dmenu_backend = ''"fuzzel"'';
          };
          "gopass/config".text = ''
            [mounts]
              path = /home/hattivatt/.local/share/passage
            [recipients]
              hash = 52f4faa4c0314b06155c7bfd6447f41345bc74b89d1af4a1fadf4836884514f4
            [age]
              agent-timeout = 36000
              agent-enabled = true
          '';
        };
      };
      systemd.user.services.gopass-age-agent = {
        after = [
          "graphical-session.target"
          "sops-nix.service"
        ];
        partOf = [ "graphical-session.target" ];
        serviceConfig = {
          ExecStart = "${pkgs.local.gopass}/bin/gopass age agent start";
          ExecStartPost = "${pkgs.bash}/bin/bash -c 'until ${pkgs.local.gopass}/bin/gopass age agent status; do sleep 0.2; done'";
          Restart = "on-failure";
        };
        wantedBy = [ "graphical-session.target" ];
      };
      systemd.user.services.gopass-secret-service = {
        description = "gopass Secret Service";
        after = [
          "graphical-session.target"
          "sops-nix.service"
          "gopass-age-agent.service"
        ];
        wants = [ "gopass-age-agent.service" ];
        partOf = [ "graphical-session.target" ];
        serviceConfig = {
          Type = "dbus";
          BusName = "org.freedesktop.secrets";
          ExecStart = "${pkgs.local.gopass}/bin/gopass secret-service serve";
          Restart = "on-failure";
          RestartSec = 5;
        };
        wantedBy = [ "graphical-session.target" ];
      };
    };
}
