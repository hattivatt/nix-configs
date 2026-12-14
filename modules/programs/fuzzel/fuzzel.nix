{
  flake.modules.nixos.fuzzel =
    {
      config,
      inputs,
      pkgs,
      ...
    }:
    let
      user = config.my.user;
      ini = pkgs.formats.ini { };
      ctp = inputs.catppuccin.packages.${pkgs.stdenv.hostPlatform.system};
    in
    {
      hjem.users.${user} = {
        packages = [ pkgs.fuzzel ];
        xdg.config.files."fuzzel/fuzzel.ini".source = ini.generate "fuzzel.ini" {
          main = {
            icon-theme = "Papirus";
            launch-prefix = "uwsm app -- ";
            lines = 20;
            width = 50;
            image-size-ratio = 0.5;
            include = "${ctp.fuzzel}/catppuccin-mocha/red.ini";
          };
          colors = {
            background = "1e1e2edd";
            text = "cdd6f4ff";
            prompt = "bac2deff";
            placeholder = "7f849cff";
            input = "cdd6f4ff";
            match = "f38ba8ff";
            selection = "585b70ff";
            selection-text = "cdd6f4ff";
            selection-match = "f38ba8ff";
            counter = "7f849cff";
            border = "f38ba8ff";
          };
        };
      };
    };
}
