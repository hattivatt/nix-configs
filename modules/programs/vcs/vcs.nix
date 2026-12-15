{
  flake.modules.nixos.vcs =
    { pkgs, config, ... }:
    let
      toml = pkgs.formats.toml { };
    in
    {
      programs.git = {
        enable = true;
        lfs.enable = true;
        config = {
          user = {
            email = "hattivatt@disroot.org";
            name = "Vladimir Vasilenko";
          };
          push.autoSetupRemote = true;
          protocol."file".allow = "always";
          filter."lfs" = {
            required = true;
          };
          credential = {
            helper = [
              "cache"
              "gopass"
            ];
          };
        };
      };
      hjem.users.${config.my.user} = {
        packages = with pkgs; [
          jujutsu
          difftastic
          gh
        ];
        xdg.config.files = {
          "jj/config.toml".source = toml.generate "jj.toml" {
            user = {
              email = "hattivatt@disroot.org";
              name = "Vladimir Vasilenko";
            };
            aliases = {
              init = [
                "git"
                "init"
                "--colocate"
              ];
              tug = [
                "bookmark"
                "move"
                "--from"
                "heads(::@ & bookmarks())"
                "--to"
                "@"
              ];
            };
            ui.diff-formatter = [
              "${pkgs.difftastic}/bin/difft"
              "--color=always"
              "--display=side-by-side-show-both"
              "--sort-paths"
              "--width=$width"
              "$left"
              "$right"
            ];
          };
          "gh/config.yml".text = ''
            %YAML 1.1
            ---
            version: '1'
          '';
        };
      };
    };
}
