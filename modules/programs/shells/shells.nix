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
    { inputs, pkgs, ... }:
    {
      imports = [
        inputs.self.modules.homeManager.fastfetch
        inputs.self.modules.homeManager.nushell
        inputs.self.modules.homeManager.zsh
        inputs.self.modules.homeManager.starship
      ];
      xdg.configFile."carapace/bridge/fish/config.fish".text = ''
        set -ga fish_complete_path \
          /etc/profiles/per-user/$USER/share/fish/vendor_completions.d \
          /run/current-system/sw/share/fish/vendor_completions.d
      '';
      programs.bash = {
        enable = true;
        enableCompletion = true;
        initExtra = ''
          if ! [ "$TERM" = "dumb" ] && [ -z "$BASH_EXECUTION_STRING" ]; then
            exec nu
          fi
        '';
      };
      home.shellAliases = {
        vim = "nvim";
        vimd = "nvim -d";
        wget = "wget --hsts-file='$XDG_DATA_HOME/wget-hsts'";
        vs = "vaultsearch";
        tf = "terraform";
        tg = "terragrunt";
        gnb = "git checkout -b";
        gpl = "git pull";
        gcm = "git commit -a";
        gadd = "git add .";
        gph = "git push";
        syncmovies = "rclone sync /home/hattivatt/Downloads/MoviesAndShows /run/media/hattivatt/UD12/Movies -P --transfers 8 --checkers 16";
        jgi = "jj git init --colocate";
        jd = "jj describe";
        jgf = "jj git fetch";
        jgp = "jj git push";
        obn = "nvim ~/Notes/ObsidianNotes/QuickNote.md";
        ll = "ls -la";
      };
      programs.carapace = {
        enable = true;
        package = pkgs.local.carapace;
        enableNushellIntegration = true;
        enableZshIntegration = true;
      };
      programs.zoxide = {
        enable = true;
        enableNushellIntegration = true;
        enableZshIntegration = true;
      };
    };
}
