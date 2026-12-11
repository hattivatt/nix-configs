{
  flake.modules.homeManager.foot = {
    programs.foot = {
      enable = true;
      settings = {
        main = {
          term = "xterm-256color";
          font = "FiraCodeNerdFontMono:size=11";
          selection-target = "both";
        };
        bell.system = false;
        colors-dark.alpha = 0.9;
        colors-light.alpha = 0.9;
        key-bindings = {
          scrollback-up-page = "Page_Up Shift+Page_Up";
          scrollback-down-page = "Page_Down Shift+Page_Down";
          pipe-scrollback = ''[sh -c 'f=$(mktemp) && cat - > "$f" && foot nvim -R "$f"; rm -f "$f"'] Control+Shift+h'';
          pipe-command-output = "[wl-copy] Control+Shift+g";
        };
      };
    };
  };
}
