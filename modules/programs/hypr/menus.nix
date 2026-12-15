{
  flake.modules.nixos.hyprland =
    {
      config,
      pkgs,
      lib,
      ...
    }:
    let
      user = config.my.user;
      yaml = pkgs.formats.yaml { };

      mkMenu =
        name: menu:
        let
          configFile = yaml.generate "wlr-which-key-${name}.yaml" {
            font = "JetBrainsMono Nerd Font 28";
            anchor = "center";
            background = "#1E1E2D";
            color = "#CDD6F4";
            border = "#F38BA8";
            separator = " ➜ ";
            border_width = 2;
            corner_r = 1;
            padding = 15;
            rows_per_column = 15;
            column_padding = 25;
            inherit menu;
          };
        in
        lib.getExe (
          pkgs.writeShellScriptBin "menu-${name}" ''
            exec ${lib.getExe pkgs.wlr-which-key} ${configFile}
          ''
        );

      menus = lib.mapAttrs' (name: { key, items }: lib.nameValuePair key (mkMenu name items)) {
        special = {
          key = "S";
          items = [
            {
              key = "t";
              desc = "Mails";
              cmd = ''hyprctl 'dispatch hl.dsp.workspace.toggle_special("th")' '';
            }
            {
              key = "s";
              desc = "Spotify";
              cmd = ''hyprctl 'dispatch hl.dsp.workspace.toggle_special("sp")' '';
            }
            {
              key = "q";
              desc = "Torrents";
              cmd = ''hyprctl 'dispatch hl.dsp.workspace.toggle_special("qb")' '';
            }
            {
              key = "i";
              desc = "Temp text";
              cmd = ''hyprctl 'dispatch hl.dsp.workspace.toggle_special("txtbuff")' '';
            }
          ];
        };
        chats = {
          key = "Z";
          items = [
            {
              key = "t";
              desc = "Telegram";
              cmd = ''hyprctl 'dispatch hl.dsp.focus({window = "class:org.telegram.desktop"})' '';
            }
            {
              key = "d";
              desc = "Discord";
              cmd = ''hyprctl 'dispatch hl.dsp.focus({window = "class:vesktop"})' '';
            }
            {
              key = "s";
              desc = "Slack";
              cmd = ''hyprctl 'dispatch hl.dsp.focus({window = "class:slack"})' '';
            }
            {
              key = "m";
              desc = "Mattermost";
              cmd = ''hyprctl 'dispatch hl.dsp.focus({window = "class:Mattermost.Desktop"})' '';
            }
          ];
        };
        devices = {
          key = "M";
          items = [
            {
              key = "w";
              desc = "Connect to Wi-Fi";
              cmd = "device-manager wifi";
            }
            {
              key = "u";
              desc = "Unmount devices";
              cmd = "device-manager unmount";
            }
            {
              key = "m";
              desc = "Play media";
              cmd = "medialist";
            }
            {
              key = "b";
              desc = "Bluetooth devices";
              cmd = "device-manager bt";
            }
            {
              key = "c";
              desc = "Contacts";
              cmd = "contacts";
            }
          ];
        };
        power = {
          key = "Q";
          items = [
            {
              key = "q";
              desc = "Shutdown";
              cmd = "systemctl poweroff";
            }
            {
              key = "r";
              desc = "Reboot";
              cmd = "systemctl reboot";
            }
            {
              key = "l";
              desc = "Lock";
              cmd = "hyprctl switchxkblayout all 0 && gopass age agent lock && uwsm app -- hyprlock";
            }
            {
              key = "L";
              desc = "Logout";
              cmd = "uwsm stop";
            }
            {
              key = "b";
              desc = "Reset Quickshell";
              cmd = "systemctl --user restart quickshell";
            }
            {
              key = "f";
              desc = "Kill wl-kbptr";
              cmd = "killall wl-kbptr";
            }
          ];
        };
      };
    in
    {
      hjem.users.${user}.xdg.config.files."hypr/menus.lua".text = ''
        return ${lib.generators.toLua { } menus}
      '';
    };
}
