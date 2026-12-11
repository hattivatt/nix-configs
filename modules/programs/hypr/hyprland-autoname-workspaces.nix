{
  flake.modules.homeManager.hyprland-autoname-workspaces =
    { pkgs, ... }:
    let
      toml = pkgs.formats.toml { };
    in
    {
      home.packages = with pkgs; [
        local.hyprland-autoname-workspaces
      ];
      systemd.user.services.hyprland-autoname-workspaces = {
        Unit = {
          After = [ "graphical-session.target" ];
          PartOf = [ "graphical-session.target" ];
        };
        Service = {
          ExecStart = "${pkgs.local.hyprland-autoname-workspaces}/bin/hyprland-autoname-workspaces";
          Restart = "always";
          RestartSec = 1;
        };
        Install.WantedBy = [ "graphical-session.target" ];
      };
      xdg.configFile."hyprland-autoname-workspaces/config.toml".force = true;
      xdg.configFile."hyprland-autoname-workspaces/config.toml".source = toml.generate "config.toml" {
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
}
