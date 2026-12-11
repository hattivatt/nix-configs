{
  flake.modules.homeManager.hyprland =
    { lib, ... }:
    let
      lua = lib.generators.mkLuaInline;
      on = event: body: {
        _args = [
          event
          (lua "function() ${body} end")
        ];
      };
      exec = cmd: ''hl.exec_cmd("${cmd}")'';
    in
    {
      wayland.windowManager.hyprland.settings.on = [
        (on "hyprland.start" ''
          ${exec "uwsm app -- Telegram"}
          ${exec "uwsm app -- mattermost-desktop"}
          ${exec "uwsm app -- slack --use-angle=opengl"}
          ${exec "uwsm app -- vesktop"}
          ${exec "uwsm app -- zen-beta"}
          ${exec "uwsm app -- obsidian"}
          ${exec "uwsm app -- foot -a aerc -e aerc"}
          ${exec "sleep 3 && uwsm app -- foot -a khal  -e khal interactive"}
          ${exec "uwsm app -- foot -a txtbuff -e nvim -n /tmp/txtbuff"}
        '')
      ];
    };
}
