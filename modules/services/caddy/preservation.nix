{
  flake.modules.nixos.caddy = {
    preservation.preserveAt."/persist".directories = [
      "/var/lib/caddy"
    ];
  };
}
