{ inputs, ... }:
{
  flake.modules.nixos.thevalley =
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
            hashedPasswordFile = "/persist/passwd";
            description = "Vladimir";
            extraGroups = [
              "networkmanager"
              "wheel"
            ];
            shell = pkgs.bash;
          };
        };
      };
    };
}
