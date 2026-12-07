{ inputs, ... }:
{
  flake.modules.nixos.thecomet =
    { pkgs, ... }:
    {
      users = {
        mutableUsers = false;
        users = {
          root.hashedPassword = "!";
          hattivatt = {
            uid = 1000;
            isNormalUser = true;
            createHome = true;
            hashedPassword = "!";
            linger = true;
            openssh.authorizedKeys.keys = [
              "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIG9KxAw6E4ZY82Hh83tQUBcomPanlJ6pvIURZnULzDK3"
            ];
            description = "Vladimir";
            extraGroups = [
              "wheel"
              "docker"
            ];
            shell = pkgs.bash;
          };
        };
      };
      home-manager = {
        extraSpecialArgs = { inherit inputs; };
        users.hattivatt = {
          imports = with inputs.self.modules.homeManager; [
            system-server
          ];
          dconf.enable = false;
          sops.defaultSopsFile = "${inputs.secrets}/server.yaml";
          services.syncthing.settings.folders."/var/lib/gadgetbridge-export" = {
            id = "w4o7s-4vbvw";
            label = "Gadgetbridge";
            type = "receiveonly";
            devices = [ "Pixel 9" ];
            ignorePerms = true;
          };
        };
      };
    };
}
