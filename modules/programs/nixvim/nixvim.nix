{
  flake.modules.homeManager.nixvim =
    { inputs, ... }:
    {
      imports = [ inputs.nixvim.homeModules.nixvim ];
      programs.nixvim = {
        enable = true;
        colorschemes.catppuccin = {
          enable = true;
          settings = {
            background.dark = "mocha";
            flavour = "mocha";
            transparent_background = true;
          };
        };
        clipboard.register = "unnamedplus";
        globalOpts = {
          termguicolors = true;
        };
        diagnostic.settings = {
          virtual_lines.current_line = true;
        };
        performance.byteCompileLua.enable = true;
        opts = {
          encoding = "utf-8";
          fileencodings = "utf-8,euc-kr";
          number = true;
          relativenumber = true;
          cursorline = true;
          cursorcolumn = true;
          undofile = true;
          title = true;
          expandtab = true;
          tabstop = 2;
          softtabstop = 2;
          shiftwidth = 2;
          ignorecase = true;
          smartcase = true;
          signcolumn = "yes";
          scrolloff = 8;
          updatetime = 250;
          conceallevel = 2;
        };
        globals.mapleader = " ";
        autoCmd = [
          {
            event = [
              "FileType"
            ];
            pattern = [
              "hcl"
            ];
            callback = {
              __raw = ''
                function(args)
                  vim.opt_local.commentstring = "# %s"
                end
              '';
            };
          }
          {
            event = [
              "InsertLeave"
              "CmdlineLeave"
            ];
            callback = {
              __raw = ''
                function()
                  if vim.env.HYPRLAND_INSTANCE_SIGNATURE then
                    vim.system({ "hyprctl", "switchxkblayout", "all", "0" })
                  end
                end
              '';
            };
          }
        ];
      };
    };
}
