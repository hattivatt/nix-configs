{
  flake.modules.nixos.zen-browser =
    {
      inputs,
      pkgs,
      config,
      lib,
      ...
    }:
    let
      user = config.my.user;
      mkUserJs =
        settings:
        lib.concatStringsSep "\n" (
          lib.mapAttrsToList (
            name: value: "user_pref(${builtins.toJSON name}, ${builtins.toJSON value});"
          ) settings
        );
    in
    {
      environment.systemPackages = [
        (inputs.zen-browser.packages.${pkgs.stdenv.hostPlatform.system}.beta.override {
          policies = {
            AutofillAddressEnabled = true;
            AutofillCreditCardEnabled = false;
            DisableAppUpdate = true;
            DisableFeedbackCommands = true;
            DisableFirefoxStudies = true;
            DisablePocket = true;
            DisableTelemetry = true;
            DontCheckDefaultBrowser = true;
            NoDefaultBookmarks = true;
            OfferToSaveLogins = false;
            EnableTrackingProtection = {
              Value = true;
              Locked = true;
              Cryptomining = true;
              Fingerprinting = true;
            };
          };
          nativeMessagingHosts = [
            pkgs.browserpass
            pkgs.gopass-jsonapi
          ];
        })
      ];
      hjem.users.${user} = {
        xdg.config.files = {
          "zen/default/chrome/userChrome.css".source = ./theme/userChrome.css;
          "zen/default/chrome/userContent.css".source = ./theme/userContent.css;
          "zen/default/user.js".text = mkUserJs {
            "extensions.autoDisableScopes" = 0;
            "browser.download.dir" = "/home/hattivatt/Downloads/Temporary";
            "browser.download.folderList" = 2;
            "browser.download.panel.shown" = true;
            "browser.download.useDownloadDir" = false;
            "browser.tabs.insertRelatedAfterCurrent" = false;
            "extensions.activeThemeID" = "firefox-compact-dark@mozilla.org";
            "general.autoScroll" = true;
            "toolkit.legacyUserProfileCustomizations.stylesheets" = true;
            "zen.tabs.select-recently-used-on-close" = false;
            "zen.tab-unloader.timeout-minutes" = 120;
            "zen.theme.accent-color" = "#f6b0ea";
            "zen.theme.color-prefs.use-workspace-colors" = false;
            "zen.theme.gradient-legacy-version" = 0;
            "zen.themes.updated-value-observer" = true;
            "zen.urlbar.behavior" = "float";
            "zen.view.compact.enable-at-startup" = true;
            "zen.view.show-clear-tabs-button" = false;
            "zen.view.show-newtab-button-border-top" = true;
            "zen.view.show-newtab-button-top" = false;
            "zen.view.sidebar-expanded.on-hover" = false;
            "zen.welcome-screen.seen" = true;
            "zen.workspaces.container-specific-essentials-enabled" = true;
            "zen.workspaces.continue-where-left-off" = true;
            "zen.workspaces.force-container-workspace" = true;
            "zen.workspaces.show-workspace-indicator" = false;
            "zen.pinned-tab-manager.close-shortcut-behavior" = "unload-switch";
            "zen.view.window.scheme" = 0;
            "services.sync.engine.addons" = false;
            "services.sync.engine.passwords" = false;
            "services.sync.engine.prefs" = false;
            "services.sync.engine.prefs.modified" = false;
            "services.sync.engine.workspaces" = true;
          };
        };
      };
    };
}
