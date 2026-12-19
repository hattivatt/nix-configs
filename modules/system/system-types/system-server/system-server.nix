{ inputs, ... }:
{
  flake.modules.nixos.system-server = {
    imports = with inputs.self.modules.nixos; [
      system-cli
      nix-gc
      rebuild
      docker
      caddy
      server-apps
      serverkeys
      foundryvtt
      syncthing
      agents-server
    ];
  };
}
