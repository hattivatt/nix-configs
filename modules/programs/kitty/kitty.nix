{
  flake.modules.nixos.kitty =
    {
      pkgs,
      config,
      ...
    }:
    let
      user = config.my.user;
    in
    {
      hjem.users.${user} = {
        packages = [ pkgs.kitty ];
        xdg.config.files."kitty/kitty.conf".text = ''
          font_family FiraCode Nerd Font Mono
          font_size 11

          include ${pkgs.kitty-themes}/share/kitty-themes/themes/Catppuccin-Mocha.conf

          # Shell integration is sourced and configured manually
          shell_integration no-rc

          background_opacity 0.9
          copy_on_select clipboard
          enable_audio_bell no
          term xterm-256color

          map page_down scroll_page_down
          map page_up scroll_page_up
        '';
      };
    };
}
