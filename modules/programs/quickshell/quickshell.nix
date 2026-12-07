{
  flake.modules.homeManager.quickshell =
    {
      pkgs,
      lib,
      osConfig ? null,
      ...
    }:
    {
      home.packages = with pkgs; [
        local.phone_battery
      ];
      programs.quickshell = lib.mkMerge [
        {
          enable = true;
          activeConfig = "main";
          configs.main = ./configs;
          systemd.enable = true;
        }
        (lib.mkIf (osConfig != null) {
          package = pkgs.quickshell;
        })
        (lib.mkIf (osConfig == null) {
          package = pkgs.emptyDirectory;
        })
      ];
    };
}
