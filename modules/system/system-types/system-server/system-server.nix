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
      gopass
      syncthing
      agents-server
      theme
    ];
  };
  flake.modules.homeManager.system-server = {
    imports = with inputs.self.modules.homeManager; [
      system-cli
      theme
    ];
  };
}
