{
  flake.modules.nixos.hyprland-autoname-workspaces =
    {
      config,
      pkgs,
      ...
    }:
    let
      user = config.my.user;
      toml = pkgs.formats.toml { };
    in
    {
      hjem.users.${user} = {
        packages = with pkgs; [
          local.hyprland-autoname-workspaces
        ];
        xdg.config.files."hyprland-autoname-workspaces/config.toml".source = toml.generate "config.toml" {
          version = "1.2.0";
          format = {
            dedup = true;
            dedup_inactive_fullscreen = false;
            delim = " ";
            client = "{icon}{delim}";
            client_active = "{icon}";
            workspace = "{clients}{delim}";
            workspace_empty = "{id}{delim}{clients}";
            client_dup = "{icon}{counter_sup}{delim}";
            client_dup_fullscreen = "[{icon}]{delim}{icon}{counter_unfocused_sup}";
            client_fullscreen = "[{icon}]{delim}";
          };
          title_in_class = {
            "(zen|helium)" = {
              "(?i)youtube" = "";
              ".*GitLab.*" = "";
              ".*GitHub.*" = "";
              "(?i)jira" = "󰌃";
              "(?i)grafana" = "󰄨";
            };
            "(foot|kitty)" = {
              "Yazi.*" = "";
              ".*Nvim.*" = "";
              "(?i)(vpn|\\bwcnr?\\b)" = "󰖂";
              "(?i)foundry.*" = "󰇊";
              "sofka" = "󱃾";
              "(?i)(opencode|\\bpi\\b)" = "󰚩";
              "(?i)lazyjira" = "󰌃";
              "(?i)\\bssh\\b" = "󰣀";
              "(?i)herdr" = "";
            };
          };
          initial_title_in_class = {
            "luajit.*" = {
              "KOReader" = "";
            };
          };
          class = {
            DEFAULT = "󰫍";
            helium = "";
            discord = "󰙯";
            vesktop = "󰙯";
            obsidian = "󱞂";
            krita = "";
            mpv = "";
            pavucontrol = "󰋋";
            slack = "󰒱";
            steam = "";
            "org.telegram.desktop" = "";
            udiskie = "";
            zen = "";
            foot = "";
            Kitty = "";
            "pcmanfm-qt" = "";
            mattermost-desktop = "";
            Mattermost = "";
            Exodus = "󰠓";
            "io.github.kaii_lb.Overskride" = "󰂯";
            "com.t3tools.T3Code" = "󰚩";
            "org.pwmt.zathura" = "";
            ".virt-manager-wrapped" = "󰢹";
            engrampa = "";
            "org.kde.kdeconnect.app" = "󰄜";
          };
          exclude = {
            "" = "^$";
            "org\\.gnupg\\.pinentry-qt" = ".*";
            "org\\.kde\\.polkit-kde-authentication-agent-1" = ".*";
            "xdg-desktop-portal-gtk" = ".*";
            "termfilechooser" = ".*";
          };
        };
      };
      systemd.user.services.hyprland-autoname-workspaces = {
        after = [ "graphical-session.target" ];
        partOf = [ "graphical-session.target" ];
        serviceConfig = {
          ExecStart = "${pkgs.local.hyprland-autoname-workspaces}/bin/hyprland-autoname-workspaces";
          Restart = "always";
          RestartSec = 1;
        };
        wantedBy = [ "graphical-session.target" ];
      };
    };
}
