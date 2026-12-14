{
  flake.modules.nixos.herdr =
    { config, pkgs, ... }:
    let
      user = config.my.user;
      toml = pkgs.formats.toml { };
    in
    {
      hjem.users.${user} = {
        packages = [ pkgs.llm-agents.herdr ];
        xdg.config.files."herdr/config.toml".source = toml.generate "herdr.toml" {
          onboarding = false;
          terminal.default_shell = "nu";
          worktrees.directory = "${config.hjem.users.${user}.xdg.data.directory}/herdr";
          keys = {
            prefix = "ctrl+s";
          };
          ui = {
            show_agent_labels_on_pane_borders = true;
            hide_tab_bar_when_single_tab = true;
            toast.delivery = "system";
            sound.enabled = false;
            window_title = "herdr: {workspace}";
          };
        };
      };
    };
}
