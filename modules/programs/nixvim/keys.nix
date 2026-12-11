{
  flake.modules.homeManager.nixvim = {
    programs.nixvim.keymaps = [
      # Gitsigns
      {
        mode = "n";
        key = "<leader>tb";
        action = "<cmd>Gitsigns toggle_current_line_blame<cr>";
        options.desc = "Toggle git blame in line";
      }
      # Flash
      {
        mode = [
          "n"
          "x"
          "o"
        ];
        key = "f";
        action.__raw = ''function() require("flash").jump() end'';
        options.desc = "Flash jump";
      }
      {
        mode = [
          "n"
          "x"
          "o"
        ];
        key = "F";
        action.__raw = ''function() require("flash").treesitter() end'';
        options.desc = "Flash treesitter";
      }
      # Lsp
      {
        mode = "n";
        key = "K";
        action = "<cmd>lua vim.lsp.buf.hover()<cr>";
        options.desc = "Show LSP info";
      }
      {
        mode = "n";
        key = "gd";
        action = "<cmd>lua vim.lsp.buf.definition()<cr>";
        options.desc = "Show LSP info";
      }
      {
        mode = [
          "n"
          "v"
        ];
        key = "<leader>ca";
        action = "<cmd>lua vim.lsp.buf.code_action()<cr>";
        options.desc = "Show LSP info";
      }
      #Telecope
      {
        mode = "n";
        key = "<C-p>";
        action = "<cmd>Telescope find_files<cr>";
        options.desc = "Find files in current project";
      }
      {
        mode = "n";
        key = "<leader>fg";
        action = "<cmd>Telescope live_grep<cr>";
        options.desc = "Find lines in content of current dir";
      }
      {
        mode = "n";
        key = "<leader>ls";
        action = "<cmd>Telescope buffers<cr>";
        options.desc = "Search buffets";
      }
      {
        mode = "n";
        key = "<leader><leader>";
        action = "<cmd>Telescope commands<cr>";
        options.desc = "Search commands";
      }
      {
        mode = "n";
        key = "<leader>ff";
        action = "<cmd>Obsidian search<cr>";
        options.desc = "Find lines in notes";
      }
      {
        mode = "n";
        key = "<leader>ot";
        action = "<cmd>Obsidian tags<cr>";
        options.desc = "Search obsidian tags";
      }
      {
        mode = "n";
        key = "<leader>os";
        action = "<cmd>Obsidian quick_switch<cr>";
        options.desc = "Switch between obsidian notes";
      }
      #Yazi
      {
        mode = "n";
        key = "<C-n>";
        action = "<cmd>Yazi<cr>";
        options.desc = "Open yazi at the current file";
      }
    ];
  };
}
