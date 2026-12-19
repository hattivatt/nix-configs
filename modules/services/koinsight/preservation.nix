{
  flake.modules.nixos.koinsight = {
    preservation.preserveAt."/persist".directories = [
      {
        directory = "/var/lib/koinsight";
        group = "koinsight";
        user = "koinsight";
      }
    ];
  };
}
