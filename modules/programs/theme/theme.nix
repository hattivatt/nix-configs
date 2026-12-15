{
  flake.modules.nixos.theme =
    {
      config,
      inputs,
      pkgs,
      ...
    }:
    let
      user = config.my.user;
      ini = pkgs.formats.ini { };
      ctp = inputs.catppuccin.packages.${pkgs.stdenv.hostPlatform.system};
    in
    {
      nix.settings = {
        extra-substituters = [ "https://catppuccin.cachix.org" ];
        extra-trusted-public-keys = [
          "catppuccin.cachix.org-1:noG/4HkbhJb+lUAdKrph6LaozJvAeEEZj4N732IysmU="
        ];
      };
      environment = {
        systemPackages = with pkgs; [
          (catppuccin-gtk.override {
            accents = [ "red" ];
            variant = "mocha";
          })
          (catppuccin-papirus-folders.override {
            flavor = "mocha";
            accent = "red";
          })
          ctp.cursors.mochaRed
        ];
        sessionVariables = {
          XCURSOR_THEME = "catppuccin-mocha-red-cursors";
          XCURSOR_SIZE = "24";
          HYPRCURSOR_THEME = "catppuccin-mocha-red-cursors";
          HYPRCURSOR_SIZE = "24";
        };
      };
      programs.dconf = {
        enable = true;
        profiles = {
          user.databases = [
            {
              lockAll = true;
              settings."org/gnome/desktop/interface" = {
                color-scheme = "prefer-dark";
                gtk-theme = "catppuccin-mocha-red-standard+default";
                icon-theme = "Papirus-Dark";
                cursor-theme = "catppuccin-mocha-red-cursors";
              };
            }
          ];
        };
      };
      qt = {
        enable = true;
        platformTheme = "qt5ct";
        style = "kvantum";
      };
      hjem.users.${user} = {
        xdg.config.files = {
          "gtk-3.0/settings.ini".source = ini.generate "gtk3.ini" {
            Settings = {
              gtk-application-prefer-dark-theme = true;
              gtk-icon-theme-name = "Papirus-Dark";
              gtk-theme-name = "catppuccin-mocha-red-standard+default";
            };
          };
          "gtk-4.0/settings.ini".source = ini.generate "gtk4.ini" {
            Settings = {
              gtk-application-prefer-dark-theme = true;
              gtk-icon-theme-name = "Papirus-Dark";
              gtk-interface-color-scheme = "dark";
              gtk-theme-name = "catppuccin-mocha-red-standard+default";
            };
          };
          "Kvantum/catppuccin-mocha-red".source = "${ctp.kvantum}/share/Kvantum/catppuccin-mocha-red";
          "Kvantum/kvantum.kvconfig".text = ''
            [General]
            theme=catppuccin-mocha-red
          '';
          "qt5ct/qt5ct.conf".source = ini.generate "qt5ct.conf" {
            Appearance = {
              icon_theme = "Papirus-Dark";
              standard_dialogs = "xdgdesktopportal";
              style = "kvantum";
            };
          };
          "qt6ct/qt6ct.conf".source = ini.generate "qt6ct.conf" {
            Appearance = {
              icon_theme = "Papirus-Dark";
              standard_dialogs = "xdgdesktopportal";
              style = "kvantum";
            };
          };
        };
        xdg.data.files."icons/default/index.theme".text = ''
          [Icon Theme]
          Name=Default
          Comment=Default Cursor Theme
          Inherits=catppuccin-mocha-red-cursors
        '';
      };
    };
  flake.modules.homeManager.theme =
    { inputs, ... }:
    {
      imports = [ inputs.catppuccin.homeModules.catppuccin ];
      catppuccin = {
        enable = true;
        autoEnable = true;
        flavor = "mocha";
        accent = "red";
      };
    };
}
