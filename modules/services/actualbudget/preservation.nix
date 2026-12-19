{
  flake.modules.nixos.actualbudget = {
    preservation.preserveAt."/persist".directories = [
      "/var/lib/actual"
    ];
  };
}
