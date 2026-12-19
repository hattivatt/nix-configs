{
  flake.modules.nixos.docker = {
    preservation.preserveAt."/persist".directories = [
      "/var/lib/docker"
    ];
  };
}
