{
  flake.modules.nixos.syncthing =
    {
      config,
      ...
    }:
    let
      user = config.my.user;
    in
    {
      sops = {
        secrets.syncthing_gui = {
          owner = user;
          group = "users";
        };
      };
      services.syncthing = {
        enable = true;
        user = user;
        group = "users";
        dataDir = "/home/${user}";
        configDir = "/home/${user}/.local/state/syncthing";
        overrideDevices = false;
        guiPasswordFile = config.sops.secrets.syncthing_gui.path;
        openDefaultPorts = true;
        settings = {
          gui.user = user;
          devices = {
            "Pixel 9" = {
              id = "XJLZHCK-SDSGKC3-MLCH6EU-JBUZICN-X4GDWGP-KDVCFCD-VH7EV2Z-OJ4DXQT";
            };
          };
          folders = {
            "${config.hjem.users.${user}.directory}/Notes" = {
              id = "b76m5-llmfh";
              label = "Notes";
              versioning.type = "simple";
              devices = [
                "thevalley"
                "Pixel 9"
                "thecomet"
              ];
              ignorePatterns = [
                ".obsidian"
                ".git"
              ];
            };
            "${config.hjem.users.${user}.directory}/Projects" = {
              label = "work";
              versioning.type = "simple";
              devices = [
                "thevalley"
                "thecomet"
              ];
              ignorePatterns = [
                "work"
              ];
            };
            "${config.hjem.users.${user}.xdg.data.directory}/FoundryVTT/common" = {
              label = "Foundry";
              versioning.type = "simple";
              devices = [
                "thevalley"
                "thecomet"
              ];
            };
          };
        };
      };
    };
}
