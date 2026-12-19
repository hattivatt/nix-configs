{
  flake.modules.nixos.disko-imp-luks-btrfs-subvol = {
    preservation.preserveAt."/persist".files = [
      {
        file = "/etc/machine-id";
        inInitrd = true;
        how = "symlink";
        configureParent = true;
      }
    ];
    preservation.preserveAt."/persist".directories = [
      "/etc/ssh"
    ];
  };
  flake.modules.nixos.disko-simple-imp-btrfs = {
    preservation.preserveAt."/persist".files = [
      {
        file = "/etc/ssh/ssh_host_ed25519_key";
        how = "symlink";
        configureParent = true;
      }
      {
        file = "/etc/ssh/ssh_host_ed25519_key.pub";
        how = "symlink";
        configureParent = true;
      }
      {
        file = "/etc/ssh/ssh_host_rsa_key";
        how = "symlink";
        configureParent = true;
      }
      {
        file = "/etc/ssh/ssh_host_rsa_key.pub";
        how = "symlink";
        configureParent = true;
      }
    ];
  };
}
