{
  flake.modules.nixos.shells =
    { pkgs, ... }:
    {
      environment.shells = with pkgs; [
        bash
        zsh
        nushell
        fish
      ];
      programs.zsh.enable = true;
      programs.fish.enable = true;
    };
  flake.modules.homeManager.shells =
    { ... }:
    {
      imports = [
        ./_parts/nushell.nix
        ./_parts/zsh.nix
        ./_parts/starship.nix
        ./_parts/misc.nix
        ./_parts/fastfetch.nix
      ];
      xdg.configFile."carapace/bridge/fish/config.fish".text = ''
        set -ga fish_complete_path \
          /etc/profiles/per-user/$USER/share/fish/vendor_completions.d \
          /run/current-system/sw/share/fish/vendor_completions.d
      '';
    };
}
