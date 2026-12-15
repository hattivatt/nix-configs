{
  flake.modules.nixos.shells =
    {
      config,
      pkgs,
      inputs,
      ...
    }:
    {
      environment.shells = with pkgs; [
        bash
        zsh
        nushell
        fish
      ];
      programs.fish.enable = true;
      programs.bash = {
        completion.enable = true;
        interactiveShellInit = ''
          if ! [ "$TERM" = "dumb" ] && [ -z "$BASH_EXECUTION_STRING" ]; then
            exec nu
          fi
        '';
      };
      environment.shellAliases = {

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
      imports = [
        inputs.self.modules.nixos.fastfetch
        inputs.self.modules.nixos.nushell
        inputs.self.modules.nixos.zsh
        inputs.self.modules.nixos.starship
        inputs.self.modules.nixos.carapace
        inputs.self.modules.nixos.zoxide
      ];
    };
}
