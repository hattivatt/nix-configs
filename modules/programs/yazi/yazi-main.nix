{
  flake.modules.nixos.yazi =
    {
      pkgs,
      config,
      inputs,
      ...
    }:
    let
      user = config.my.user;
      ctp = inputs.catppuccin.packages.${pkgs.stdenv.hostPlatform.system};
      catppuccinMochaFlavor = pkgs.runCommand "catppuccin-mocha-yazi" { } ''
        mkdir -p "$out"
        substitute ${ctp.yazi}/mocha/catppuccin-mocha-maroon.toml "$out/flavor.toml" \
          --replace-fail '~/.config/yazi/Catppuccin-mocha.tmTheme' '${ctp.bat}/Catppuccin Mocha.tmTheme'
      '';
    in
    {
      hjem.users.${user} = {
        packages = with pkgs; [
          sshfs
          ouch
          archivemount
          bat
        ];
        xdg.config.files."nushell/autoload/yazi.nu".source = ./yazi.nu;
        xdg.config.files."zsh/autoload/yazi.zsh".source = ./yazi.zsh;
        xdg.data.files."applications/yazi-foot.desktop".text = ''
          [Desktop Entry]
          Name=Yazi (Foot)
          Type=Application
          Terminal=false
          Exec=env -u LD_LIBRARY_PATH foot -- yazi %f
          MimeType=inode/directory;
          NoDisplay=true
        '';
      };
      programs.yazi = {
        enable = true;
        initLua = ./init.lua;
        flavors.catppuccin-mocha = catppuccinMochaFlavor;
        settings.theme.flavor = {
          dark = "catppuccin-mocha";
          light = "catppuccin-mocha";
        };
        plugins = {
          chmod = pkgs.yaziPlugins.chmod;
          mediainfo = pkgs.yaziPlugins.mediainfo;
          starship = pkgs.yaziPlugins.starship;
          ouch = pkgs.yaziPlugins.ouch;
          kdeconnect-send = pkgs.yaziPlugins.kdeconnect-send;
          sshfs = pkgs.yaziPlugins.sshfs;
          miller = pkgs.yaziPlugins.miller;
          toggle-pane = pkgs.yaziPlugins.toggle-pane;
          piper = pkgs.yaziPlugins.piper;
          yafg = pkgs.yaziPlugins.yafg;
        };
      };
    };
}
