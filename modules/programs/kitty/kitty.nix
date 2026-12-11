{
  flake.modules.homeManager.kitty = {
    programs.kitty = {
      enable = true;
      font = {
        name = "FiraCode Nerd Font Mono";
        size = 11;
      };
      keybindings = {
        "page_up" = "scroll_page_up";
        "page_down" = "scroll_page_down";
      };
      settings = {
        term = "xterm-256color";
        enable_audio_bell = false;
        background_opacity = "0.9";
        copy_on_select = "clipboard";
      };
    };
  };
}
