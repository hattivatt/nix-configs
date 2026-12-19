{
  flake.modules.nixos.campaign-bot = {
    preservation.preserveAt."/persist".directories = [
      {
        directory = "/var/lib/campaign-bot";
        group = "campaign-bot";
        user = "campaign-bot";
      }
    ];
  };
}
