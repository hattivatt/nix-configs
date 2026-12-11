{
  flake.modules.nixos.koreader =
    { pkgs, config, ... }:
    {
      hjem.users.${config.my.user} = {
        packages = with pkgs; [ koreader ];
        xdg.data.files."fonts/fast-font".source = "${pkgs.local.fast-font}/share/fonts";
      };
    };
}
