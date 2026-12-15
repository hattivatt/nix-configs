{
  flake.modules.nixos.swaync =
    {
      config,
      inputs,
      pkgs,
      ...
    }:
    let
      user = config.my.user;
      json = pkgs.formats.json { };
      ctp = inputs.catppuccin.packages.${pkgs.stdenv.hostPlatform.system};
    in
    {
      hjem.users.${user} = {
        packages = [ pkgs.swaynotificationcenter ];
        xdg.config.files = {
          "swaync/style.css".source = pkgs.substitute {
            src = "${ctp.swaync}/mocha.css";
            substitutions = [
              "--replace-warn"
              "Ubuntu Nerd Font"
              "FiraCode Nerd Font"
            ];
          };
          "swaync/config.json".source = json.generate "swaync.json" {
            "$schema" = "/etc/xdg/swaync/configSchema.json";
            ignore-gtk-theme = true;
            positionX = "right";
            positionY = "top";
            layer = "overlay";
            control-center-layer = "top";
            layer-shell = true;
            cssPriority = "user";
            control-center-margin-top = 0;
            control-center-margin-bottom = 0;
            control-center-margin-right = 0;
            control-center-margin-left = 0;
            notification-2fa-action = true;
            notification-inline-replies = false;
            notification-icon-size = 64;
            notification-body-image-height = 100;
            notification-body-image-width = 200;
            timeout = 10;
            timeout-low = 5;
            timeout-critical = 0;
            fit-to-screen = true;
            control-center-width = 500;
            control-center-height = 600;
            notification-window-width = 400;
            keyboard-shortcuts = true;
            image-visibility = "when-available";
            transition-time = 200;
            hide-on-clear = false;
            hide-on-action = true;
            script-fail-notify = true;
            scripts = {
              quickshell-ticker = {
                exec = "${pkgs.writeShellScript "quickshell-ticker" ''
                  exec ${pkgs.quickshell}/bin/quickshell ipc -c main call notifications push -- "$SWAYNC_SUMMARY" "$SWAYNC_BODY"
                ''}";
                app-name = ".*";
              };
            };
            notification-visibility = {
              mute-all = {
                state = "muted";
                app-name = ".*";
              };
              example-name = {
                state = "enabled";
                urgency = "Low";
                app-name = "Spotify";
              };
            };
            widgets = [
              "inhibitors"
              "title"
              "dnd"
              "notifications"
            ];
            widget-config = {
              inhibitors = {
                text = "Inhibitors";
                button-text = "Clear All";
                clear-all-button = true;
              };
              title = {
                text = "Notifications";
                clear-all-button = true;
                button-text = "Clear All";
              };
              dnd = {
                text = "Do Not Disturb";
              };
              label = {
                max-lines = 5;
                text = "Label Text";
              };
              mpris = {
                image-size = 96;
                image-radius = 12;
              };
            };
          };
        };
      };
      systemd.user.services.swaync = {
        after = [ "graphical-session.target" ];
        partOf = [ "graphical-session.target" ];
        description = "Swaync notification daemon";
        restartTriggers = [
          config.hjem.users.${user}.xdg.config.files."swaync/style.css".source
          config.hjem.users.${user}.xdg.config.files."swaync/config.json".source
        ];
        serviceConfig = {
          ExecStart = "${pkgs.swaynotificationcenter}/bin/swaync";
          BusName = "org.freedesktop.Notifications";
          Restart = "on-failure";
          Type = "dbus";
        };
        unitConfig.ConditionEnvironment = "WAYLAND_DISPLAY";
        wantedBy = [ "graphical-session.target" ];
      };
    };
}
