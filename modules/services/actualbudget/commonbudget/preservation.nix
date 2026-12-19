{
  flake.modules.nixos.commonbudget = {
    preservation.preserveAt."/persist".directories = [
      {
        directory = "/var/lib/commonbudget";
        user = "commonbudget";
        group = "commonbudget";
      }
    ];
  };
}
