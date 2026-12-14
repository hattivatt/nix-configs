{ inputs, ... }:
{
  flake.modules.nixos.system-cli = {
    imports = with inputs.self.modules.nixos; [
      system-default
      shells
      cli-tools
      sops
      nixvim
      yazi
      herdr
    ];
  };
  flake.modules.homeManager.system-cli = {
    imports = with inputs.self.modules.homeManager; [
      system-default
      sops
      shells
      vcs
    ];
  };
}
