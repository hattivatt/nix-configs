{
  flake.modules.homeManager.nixvim = {
    programs.nixvim.plugins = {
      lspconfig.enable = true;
    };
    programs.nixvim.lsp = {
      servers = {
        lua_ls.enable = true;
        bashls.enable = true;
        helm_ls.enable = true;
        jsonls.enable = true;
        taplo.enable = true;
        terraformls.enable = true;
        yamlls.enable = true;
        gopls.enable = true;
        marksman.enable = true;
        nixd = {
          enable = true;
          config.settings.nixd = {
            nixpkgs.expr = ''import (builtins.getFlake "/home/hattivatt/.nixos").inputs.nixpkgs { }'';
            formatting.command = [ "nixfmt" ];
            options = {
              nixos.expr = ''(builtins.getFlake "/home/hattivatt/.nixos").nixosConfigurations.thevalley.options'';
              flake-parts.expr = ''(builtins.getFlake "/home/hattivatt/.nixos").debug.options'';
              home-manager.expr = ''(builtins.getFlake "/home/hattivatt/.nixos").nixosConfigurations.thevalley.options.home-manager.users.type.getSubOptions []'';
            };
          };
        };
      };
    };
  };
}
