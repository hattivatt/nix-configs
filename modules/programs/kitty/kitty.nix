{
  flake.modules.homeManager.kitty =
  {
    programs.kitty = {
      enable = true;
      font = {
        name = "FiraCode Nerd Font Mono";
        size = 11;
      };
      settings = {
        term = "xterm-256color";
        enable_audio_bell = false;
        background_opacity = "0.9";
      };
    };
  };
}
