{
  flake.modules.nixos.cli-tools =
    { pkgs, ... }:
    {
      environment.sessionVariables = {
        EDITOR = "nvim";
        SYSTEMD_EDITOR = "nvim";
        VISUAL = "nvim";
        DIFFPROG = "nvim -d";
        COLORTERM = "truecolor";
        PAGER = "less";
      };
      environment.systemPackages = with pkgs; [
        lshw
        p7zip
        gdu
        rsync
        rclone
        tldr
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
