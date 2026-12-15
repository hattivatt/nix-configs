{
  flake.modules.nixos.zoxide =
    {
      pkgs,
      lib,
      ...
    }:
    let
      nuconf = pkgs.runCommand "zoxide-nushell-config.nu" { } ''
        ${lib.getExe pkgs.zoxide} init nushell > "$out"
      '';
    in
    {
      programs.zoxide = {
        enable = true;
        enableZshIntegration = true;
      };
      programs.nushell.interactiveShellInit = ''
        source ${nuconf}
      '';
    };
}
