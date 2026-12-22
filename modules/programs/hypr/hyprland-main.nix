{
  flake.modules.nixos.hyprland =
    {
      config,
      inputs,
      pkgs,
      ...
    }:
    let
      user = config.my.user;
    in
    {
      programs.hyprland = {
        enable = true;
        withUWSM = true;
        xwayland.enable = true;
      };
      hjem.users.${user} = {
        packages = with pkgs; [
          hyprpicker
          hyprland-per-window-layout
          hyprsysteminfo
          wlr-which-key
          local.hide_all
        ];
        xdg.config.files = {
          "hypr/autostart.lua".source = ./configs/autostart.lua;
          "hypr/input_and_visual.lua".source = ./configs/input_and_visual.lua;
          "hypr/keybinds.lua".source = ./configs/keybinds.lua;
          "hypr/windows_and_workspace_rules.lua".source = ./configs/windows_and_workspace_rules.lua;
          "hypr/hyprland.lua".text = ''
            local xdg_config = os.getenv("XDG_CONFIG_HOME") or (os.getenv("HOME") .. "/.config")
            package.path = xdg_config .. "/hypr/?.lua;" .. xdg_config .. "/hypr/?/init.lua;" .. package.path

            require("autostart")
            require("input_and_visual")
            require("keybinds")
            require("windows_and_workspace_rules")
          '';
        };
      };
      systemd.user.services = {
        hyprland-per-window-layout = {
          after = [ "graphical-session.target" ];
          partOf = [ "graphical-session.target" ];
          path = [ config.programs.hyprland.package ];
          serviceConfig = {
            ExecStart = "${pkgs.hyprland-per-window-layout}/bin/hyprland-per-window-layout";
            Restart = "on-failure";
          };
          wantedBy = [ "graphical-session.target" ];
        };
        hyprpolkit = {
          after = [ "graphical-session.target" ];
          partOf = [ "graphical-session.target" ];
          serviceConfig = {
            ExecStart = "${pkgs.hyprpolkitagent}/libexec/hyprpolkitagent";
            Restart = "on-failure";
          };
          wantedBy = [ "graphical-session.target" ];
        };
      };
      imports = [
        inputs.self.modules.nixos.hyprlock
        inputs.self.modules.nixos.hyprland-autoname-workspaces
        inputs.self.modules.nixos.hyprpaper
      ];
    };
}
