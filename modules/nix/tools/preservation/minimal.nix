{
  flake.modules.nixos.preservation =
    { config, ... }:
    {
      preservation = {
        enable = true;
        preserveAt."/persist" = {
          directories = [
            "/var/lib/systemd"
            "/var/log"
            {
              directory = "/var/lib/nixos";
              inInitrd = true;
            }
          ];
          users.${config.my.user} = {
            directories = [
              ".nixos"
              {
                directory = ".ssh";
                mode = "0700";
              }
            ];
          };
        };
      };
    };
}
