{
  flake.modules.nixos.greetd =
    { pkgs, config, ... }:
    {
      environment.systemPackages = with pkgs; [
        tuigreet
      ];
      services.greetd = {
        enable = true;
        useTextGreeter = true;
        settings = {
          default_session.command = "${pkgs.tuigreet}/bin/tuigreet -r --sessions /run/current-system/sw/share/wayland-sessions --remember-session --asterisks";
        };
      };
    };
}
