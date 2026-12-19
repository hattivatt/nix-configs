{
  flake.modules.nixos.mytracker = {
    preservation.preserveAt."/persist".directories = [
      {
        directory = "/var/lib/mytracker";
        group = "mytracker";
        user = "mytracker";
      }
      {
        directory = "/var/lib/gadgetbridge-export";
        user = "hattivatt";
        group = "mytracker";
        mode = "2750";
      }
    ];
  };
}
