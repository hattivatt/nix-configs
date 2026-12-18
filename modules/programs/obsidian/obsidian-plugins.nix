{
  flake.modules.nixos.obsidian =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      cfg = config.my.obsidian;
      json = pkgs.formats.json { };

      mkPluginFiles =
        id: settings:
        let
          pkg = pkgs.obsidianPlugins.${id};
          pkgFiles = lib.mapAttrs' (
            file: _:
            lib.nameValuePair "${cfg.vault}/plugins/${id}/${file}" {
              source = "${pkg}/${file}";
            }
          ) (builtins.readDir pkg);
        in
        pkgFiles
        // lib.optionalAttrs (settings != { }) {
          "${cfg.vault}/plugins/${id}/data.json".source = json.generate "${id}-data.json" settings;
        };
    in
    {
      options.my.obsidian = {
        vault = lib.mkOption {
          type = lib.types.str;
          default = "Notes/ObsidianNotes/.obsidian";
        };
        plugins = lib.mkOption {
          type = lib.types.attrsOf (lib.types.attrsOf lib.types.anything);
          default = { };
        };
      };

      config = {
        hjem.users.${config.my.user}.files = {
          "${cfg.vault}/community-plugins.json".source = json.generate "community-plugins.json" (
            builtins.attrNames cfg.plugins
          );
        }
        // lib.concatMapAttrs mkPluginFiles cfg.plugins;
      };
    };
}
