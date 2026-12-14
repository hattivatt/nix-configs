{
  flake.modules.nixos.chats =
    {
      inputs,
      pkgs,
      config,
      ...
    }:
    {
      hjem.users.${config.my.user} = {
        packages = with pkgs; [
          telegram-desktop
          slack
          mattermost-desktop
        ];
        xdg.data.files."TelegramDesktop/tdata/shortcuts-custom.json".text = ''
          [
              {
                  "command": "next_chat",
                  "keys": "ctrl+j"
              },
              {
                  "command": "previous_chat",
                  "keys": "ctrl+k"
              },
              {
                  "command": "next_folder",
                  "keys": "ctrl+shift+j"
              },
              {
                  "command": "previous_folder",
                  "keys": "ctrl+shift+k"
              }
          ]
        '';
      };
      imports = [
        inputs.self.modules.nixos.vesktop
      ];
    };
}
