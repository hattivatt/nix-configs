{ inputs, ... }:
{
  # import all essential nix-tools which are used in all modules of a specific class

  flake.modules.nixos.system-default = {
    imports =
      with inputs.self.modules.nixos;
      [
        system-minimal
        hjem
        dns
      ]
      ++ (with inputs.self.modules.generic; [
        pkgs-by-name
      ]);
  };
}
