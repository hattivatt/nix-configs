{
  flake.modules.nixos.nushell =
    {
      pkgs,
      inputs,
      ...
    }:
    let
      ctp = inputs.catppuccin.packages.${pkgs.stdenv.hostPlatform.system};
    in
    {
      programs.nushell = {
        enable = true;
        interactiveShellInit = ''
          $env.config.edit_mode = "vi"
          $env.config.show_banner = false

          source ${ctp.nushell}/catppuccin_mocha.nu

          # Use nushell functions to define your right and left prompt

          # The prompt indicators are environmental variables that represent
          # the state of the prompt
          $env.PROMPT_INDICATOR_VI_INSERT = ": "
          $env.PROMPT_INDICATOR_VI_NORMAL = "〉"

          # Functions
          def ksc [] {
              kubectl config use-context (kubectl config get-contexts --output='name' | fzf)
          }
          def ced [] {
              let f = (chezmoi list | fzf)
              chezmoi edit -a $"~/($f)"
          }
          def jnew [] {
              jj git fetch
              jj new 'trunk()'
          }
          def jpn [branch: string] {
              jj git push --named $"($branch)=@"
          }
          $env.config.keybindings = ($env.config.keybindings | append [
              {
                  name: herdr-work
                  modifier: control_alt
                  keycode: char_h
                  mode: [emacs, vi_normal, vi_insert]
                  event: {
                      send: executehostcommand
                      cmd: "herdr --session zvuk"
                  }
              }
              {
                  name: herdr
                  modifier: alt
                  keycode: char_h
                  mode: [emacs, vi_normal, vi_insert]
                  event: {
                      send: executehostcommand
                      cmd: "herdr --remote thecomet"
                  }
              }
          ])
          $env.config.hooks.pre_prompt = ($env.config.hooks.pre_prompt | append [
              { ||
                  if (($env.CMD_DURATION_MS | into int) > 10000) {
                      let status = if $env.LAST_EXIT_CODE == 0 { "done" } else { $"failed (($env.LAST_EXIT_CODE))" }
                      print -n $"\e]777;notify;Command ($status);($env.PWD)\e\\"
                  }
              }
          ])
          alias vim = nvim;
          alias vimd = nvim -d;
          alias wget = wget --hsts-file='$XDG_DATA_HOME/wget-hsts';
          alias vs = vaultsearch;
          alias tf = terraform;
          alias tg = terragrunt;
          alias gnb = git checkout -b;
          alias gpl = git pull;
          alias gcm = git commit -a;
          alias gadd = git add .;
          alias gph = git push;
          alias syncmovies = rclone sync /home/hattivatt/Downloads/MoviesAndShows /run/media/hattivatt/UD12/Movies -P --transfers 8 --checkers 16;
          alias jgi = jj git init --colocate;
          alias jd = jj describe;
          alias jgf = jj git fetch;
          alias jgp = jj git push;
          alias obn = nvim ~/Notes/ObsidianNotes/QuickNote.md;
          alias ll = ls -la;
        '';
      };
    };
}
