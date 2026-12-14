{
  flake.modules.nixos.mpv =
    {
      pkgs,
      config,
      ...
    }:
    let
      scriptsDir = pkgs.symlinkJoin {
        name = "mpv-scripts";
        paths = [
          pkgs.mpvScripts.autoload
          pkgs.mpvScripts.mpris
          pkgs.local.mpv-channel-mixer
          pkgs.local.mpv-open-kinopoisk-page
          pkgs.local.mpv-file-browser
          pkgs.local.mpv-secondary-sub-hover
        ];
      };
    in
    {
      hjem.users.${config.my.user} = {
        packages = with pkgs; [
          mpv
          local.medialist
        ];
        xdg.config.files = {
          "mpv/mpv.conf".text = ''
            af=%80%pan="stereo|FL=0.707*FC+0.3*FL+0.1*BL+0.1*LFE|FR=0.707*FC+0.3*FR+0.1*BR+0.1*LFE"
            alang=%3%eng
            ao=%5%pulse
            audio-file-auto=%5%exact
            hwdec=%2%no
            log-file=%12%/tmp/mpv.log
            profile=%25%gpu-hq,builtin-pseudo-gui
            secondary-sub-visibility=%2%no
            slang=%3%rus
            target-colorspace-hint=%2%no
          '';
          "mpv/input.conf".text = ''
            ctrl+p script-message osc-playlist
            ALT+k add sub-scale +0.1
            ALT+j add sub-scale -0.1
            CTRL+j cycle secondary-sid
            CTRL+J cycle secondary-sid down
            ALT+v script-binding secondary_sub_hover/toggle-mode
            UP add volume +5
            DOWN add volume -5
            LEFT seek -2 exact
            RIGHT seek 2 exact
            B script_binding myshows_mark
            g ignore
          '';
          "mpv/script-opts".source = ./script-opts;
          "mpv/scripts".source = "${scriptsDir}/share/mpv/scripts";
        };
      };
    };
}
