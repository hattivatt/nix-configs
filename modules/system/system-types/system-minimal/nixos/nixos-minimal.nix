{
  flake.modules.nixos.system-minimal =
    { lib, ... }:
    {
      options.my.user = lib.mkOption {
        type = lib.types.str;
        default = "hattivatt";
      };
      config = {
        nixpkgs.config.allowUnfree = true;
        system.stateVersion = "26.05";

        nix.settings = {
          substituters = [
            "https://cache.nixos.org?priority=10"
            "https://nix-community.cachix.org"
          ];

          trusted-public-keys = [
            "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
            "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
          ];

          experimental-features = [
            "nix-command"
            "flakes"
          ];

          download-buffer-size = 1024 * 1024 * 1024;

          trusted-users = [
            "root"
            "@wheel"
          ];
        };

        nix.extraOptions = ''
          warn-dirty = false
          keep-outputs = true
        '';
      };
    };
}
