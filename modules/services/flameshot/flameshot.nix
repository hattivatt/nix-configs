{
  flake.modules.nixos.flameshot =
    {
      config,
      pkgs,
      ...
    }:
    let
      user = config.my.user;
      ini = pkgs.formats.ini { };
    in
    {
      hjem.users.${user} = {
        packages = [ pkgs.flameshot ];
        xdg.config.files."flameshot/flameshot.ini".source = ini.generate "flameshot.ini" {
          General = {
            contrastOpacity = 188;
            disabledTrayIcon = true;
            showAbortNotification = false;
            showDesktopNotification = false;
            showHelp = true;
            showStartupLaunchMessage = false;
            savePath = "${config.hjem.users.${user}.directory}/Pictures/screenshots";
          };
        };
      };
    };
}
