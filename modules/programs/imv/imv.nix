{
  flake.modules.nixos.imv =
    {
      pkgs,
      config,
      ...
    }:
    let
      user = config.my.user;
      ini = pkgs.formats.ini { };
    in
    {
      hjem.users.${user} = {
        packages = [ pkgs.imv ];
        xdg.config.files."imv/config".source = ini.generate "imv-config" {
          options = {
            background = "1e1e2e";
            overlay_background_color = "11111b";
            overlay_text_color = "cdd6f4";
            suppress_default_binds = false;
            scaling_mode = "full";
          };
        };
      };
    };
}
