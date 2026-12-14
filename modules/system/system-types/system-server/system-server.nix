{ inputs, ... }:
{
  flake.modules.nixos.system-server = {
    imports = with inputs.self.modules.nixos; [
      system-cli
      nix-gc
      agents
      rebuild
      docker
      caddy
      server-apps
      serverkeys
      foundryvtt
    ];
  };
  flake.modules.homeManager.system-server = {
    imports = with inputs.self.modules.homeManager; [
      system-cli
      agents-server
      pass
      theme
      syncthing
    ];
  };
}
