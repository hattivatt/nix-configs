{
  flake.modules.nixos.fastfetch =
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
        packages = [ pkgs.fastfetch ];
        xdg.config.files."fastfetch/config.jsonc".source = json.generate "fastfetch.json" {
          "$schema" = "https://github.com/fastfetch-cli/fastfetch/raw/dev/doc/json_schema.json";
          modules = [
            "title"
            "separator"
            "os"
            "host"
            "kernel"
            "uptime"
            "shell"
            "wm"
            "terminal"
            "cpu"
            "gpu"
            "memory"
            "disk"
            "battery"
            "poweradapter"
            "localip"
            "wifi"
            "datetime"
          ];
        };
      };
    };
}
