{
  flake.modules.nixos.carapace =
    {
      config,
      pkgs,
      lib,
      ...
    }:
    let
      user = config.my.user;
      nuconf = pkgs.runCommand "carapace-nushell-config.nu" { } ''
        ${lib.getExe pkgs.local.carapace} _carapace nushell \
          | sed 's|"/homeless-shelter|$"($env.HOME)|g' > "$out"
      '';
    in
    {
      environment.sessionVariables = {
        CARAPACE_BRIDGES = "fish,zsh,bash,inshellisense";
      };
      hjem.users.${user} = {
        packages = [ pkgs.local.carapace ];
        xdg.config.files = {
          "carapace/bridge/fish/config.fish".text = ''
            set -ga fish_complete_path \
              /etc/profiles/per-user/$USER/share/fish/vendor_completions.d \
              /run/current-system/sw/share/fish/vendor_completions.d
          '';
        };
      };
      programs.nushell.interactiveShellInit = ''
        source ${nuconf}
      '';
      programs.zsh.interactiveShellInit = ''
        source <(${pkgs.local.carapace}/bin/carapace _carapace zsh)
      '';
    };
}
