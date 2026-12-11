{ inputs, ... }:
{
  flake.modules.nixos.hjem =
    { config, ... }:
    {
      imports = [
        inputs.hjem.nixosModules.default
      ];
      hjem.clobberByDefault = true;
      hjem.users.${config.my.user}.enable = true;
    };
}
