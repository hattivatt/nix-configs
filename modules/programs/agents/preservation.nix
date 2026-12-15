{
  flake.modules.nixos.agents =
    { config, ... }:
    {
      preservation.preserveAt."/persist".users.${config.my.user}.directories = [
        ".config/pi"
        ".config/opencode"
        ".config/autolith"
        ".local/share/opencode"
        ".local/share/autolith"
        ".local/share/clankerland"
        ".local/share/opentui"
        ".local/state/autolith"
        ".local/state/opencode"
        ".config/t3code-v2"
        ".config/claude"
        ".t3"
        ".gemini"
      ];
    };
  flake.modules.nixos.hermes = {
    preservation.preserveAt."/persist".directories = [
      {
        directory = "/var/lib/hermes";
        group = "hermes";
        user = "hermes";
      }
    ];
  };
}
