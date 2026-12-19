{
  flake.modules.nixos.kinoboxd = {
    preservation.preserveAt."/persist".directories = [
      {
        directory = "/var/lib/kinoboxd";
        group = "kinoboxd";
        user = "kinoboxd";
      }
    ];
  };
}
