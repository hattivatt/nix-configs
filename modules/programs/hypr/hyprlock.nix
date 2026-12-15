{
  flake.modules.nixos.hyprlock =
    {
      config,
      inputs,
      pkgs,
      ...
    }:
    let
      user = config.my.user;
      ctp = inputs.catppuccin.packages.${pkgs.stdenv.hostPlatform.system};
    in
    {
      security.pam.services.hyprlock.enable = true;
      programs.hyprlock.enable = true;
      hjem.users.${user}.xdg.config.files."hypr/hyprlock.conf".text = ''
        source=${ctp.hyprlock}/mocha.conf
        $accent = $red
        $accentAlpha = $redAlpha
        source=${ctp.hyprlock}/hyprlock.conf
        background {
          blur_passes=0
          blur_size=7
          brightness=0.817200
          contrast=0.891600
          noise=0.011700
          path=/home/hattivatt/Pictures/lockscreen.png
          vibrancy=0.169600
          vibrancy_darkness=0.000000
        }
      '';
    };
}
