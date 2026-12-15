{
  flake.modules.nixos.keys =
    {
      config,
      ...
    }:
    let
      user = config.my.user;
    in
    {
      sops = {
        secrets."keys/my_ssh" = {
          path = "${config.hjem.users.${user}.directory}/.ssh/id_ed25519";
          owner = user;
          group = "users";
        };
        secrets."keys/my_ssh_pub" = {
          path = "${config.hjem.users.${user}.directory}/.ssh/id_ed25519.pub";
          owner = user;
          group = "users";
        };
        secrets."keys/my_old" = {
          path = "${config.hjem.users.${user}.directory}/.ssh/id_rsa";
          owner = user;
          group = "users";
        };
        secrets."keys/my_old_pub" = {
          path = "${config.hjem.users.${user}.directory}/.ssh/id_rsa.pub";
          owner = user;
          group = "users";
        };
      };
      environment.sessionVariables = {
        GNUPGHOME = "${config.hjem.users.${user}.xdg.data.directory}/gnupg";
      };
    };
}
