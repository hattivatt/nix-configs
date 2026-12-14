{
  flake.modules.nixos.ssh = {
    programs.ssh.hosts = {
      thecomet = {
        order = 100;
        hostName = "203.25.119.37";
        user = "hattivatt";
        Port = 30232;
      };
    };
  };
}
