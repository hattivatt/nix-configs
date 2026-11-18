{
  flake.modules.nixos.commonbudget = {
    my.persist.directories = [
      {
        directory = "/var/lib/commonbudget";
        user = "commonbudget";
        group = "commonbudget";
      }
    ];
  };
}

