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
          def jnew [] {
              jj git fetch
              jj new 'trunk()'
          }
          def jpn [branch: string] {
              jj git push --named $"($branch)=@"
          }
          $env.config.history.file_format = "sqlite"
          $env.config.cursor_shape.vi_insert = "line"
          $env.config.cursor_shape.vi_normal = "block"
          $env.config.use_kitty_protocol = true
          $env.config.completions.algorithm = "fuzzy"
          $env.config.completions.persistent_menus = true
          $env.config.max_last_result_size = 10mb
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
          $env.config.hooks.pre_execution = ($env.config.hooks.pre_execution | append { ||
              $env._notify_armed = true
          })
          $env.config.hooks.pre_prompt = ($env.config.hooks.pre_prompt | append { ||
              if ($env._notify_armed? | default false) {
                  $env._notify_armed = false
                  if ($ans.duration? | default 0sec) > 10sec {
                      let exit_code = ($ans.exit_code? | default $env.LAST_EXIT_CODE)
                      let status = if $exit_code == 0 { "done" } else { $"failed (($exit_code))" }
                      let cmd = ($ans.command? | default "Command" | str trim | str substring 0..60)
                      print -n $"\e]777;notify;($cmd) — ($status);($env.PWD)\e\\"
                  }
              }
          })
          alias vim = nvim;
          alias vimd = nvim -d;
          alias vs = vaultsearch;
          alias tf = terraform;
          alias tg = terragrunt;
          alias gnb = git checkout -b;
          alias gpl = git pull;
          alias gcm = git commit -a;
          alias gadd = git add .;
          alias gph = git push;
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
