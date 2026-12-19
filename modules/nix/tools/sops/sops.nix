{
  flake.modules.nixos.sops =
    {
      inputs,
      pkgs,
      lib,
      config,
      ...
    }:
    {
      imports = [
        inputs.sops-nix.nixosModules.sops
      ];
      environment.systemPackages = with pkgs; [
        age
        sops
      ];
      sops = {
        age.keyFile = "/persist/home/${config.my.user}/.config/sops/age/keys.txt";
        defaultSopsFile = lib.mkDefault "${inputs.secrets}/secrets.yaml";
        defaultSopsFormat = "yaml";
      };
    };
}
