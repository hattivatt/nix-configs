{
  flake.modules.nixos.zsh =
    {
      config,
      pkgs,
      inputs,
      ...
    }:
    let
      user = config.my.user;
      ctp = inputs.catppuccin.packages.${pkgs.stdenv.hostPlatform.system};
    in
    {
      environment.sessionVariables.ZDOTDIR = "${config.hjem.users.${user}.xdg.config.directory}/zsh";
      hjem.users.${user}.xdg.config.files."zsh/.zshrc".text = "";
      programs.zsh = {
        enable = true;
        enableCompletion = true;
        autosuggestions.enable = true;
        syntaxHighlighting.enable = true;
        histFile = "$HOME/.config/zsh/.zsh_history";
        interactiveShellInit = ''
          source "${ctp.zsh-syntax-highlighting}/catppuccin_mocha-zsh-syntax-highlighting.zsh"
          for f in "''${XDG_CONFIG_HOME:-$HOME/.config}"/zsh/autoload/*.zsh(N); do
            source "$f"
          done
        '';
      };
    };
}
