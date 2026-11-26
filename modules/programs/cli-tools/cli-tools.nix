{
  flake.modules.nixos.cli-tools =
    { pkgs, ... }:
    {
      environment.systemPackages = with pkgs; [
        lshw
        p7zip
        gdu
        rsync
        tldr
        trash-cli
        wget
        lsof
        dig
        fzf
        ripgrep
        net-tools
        devenv
        bubblewrap
      ];
    };
}
