{
  flake.modules.nixos.helium =
    { inputs, ... }:
    {
      imports = [
        inputs.helium-flake.nixosModules.default
      ];
      programs.helium = {
        enable = true;
        policies = {
          "HomepageLocation" = "http://127.0.0.1:30000";
        };
      };
    };
}
