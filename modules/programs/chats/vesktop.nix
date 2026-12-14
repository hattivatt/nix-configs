{
  flake.modules.nixos.vesktop =
    {
      config,
      pkgs,
      ...
    }:
    let
      user = config.my.user;
      json = pkgs.formats.json { };
    in
    {
      hjem.users.${user} = {
        packages = [ pkgs.vesktop ];
        xdg.config.files = {
          "vesktop/settings.json".source = json.generate "vesktop.json" {
            discordBranch = "stable";
            minimizeToTray = true;
            arRPC = true;
          };
          "vesktop/settings/settings.json".source = json.generate "vesktop-theme.json" {
            enabledThemes = [ "catppuccin-mocha-red.theme.css" ];
          };
          "vesktop/themes/catppuccin-mocha-red.theme.css".text = ''
            @import url("https://catppuccin.github.io/discord/dist/catppuccin-mocha-red.theme.css");
          '';
        };
      };
    };
}
