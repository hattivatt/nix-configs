{
  flake.modules.nixos.work =
    { config, ... }:
    {
      preservation.preserveAt."/persist".users.${config.my.user}.directories = [
        ".cache/terragrunt"
        ".kube"
        ".tenv"
        ".config/lazyjira"
      ];
    };
}
