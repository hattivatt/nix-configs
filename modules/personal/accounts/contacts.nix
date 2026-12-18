{
  flake.modules.nixos.accounts =
    { inputs, ... }:
    {
      my.accounts.contact.basePath = ".local/share/contacts";
      my.accounts.contact.accounts = {
        disroot = {
          url = "https://cloud.disroot.org/remote.php/dav/";
          userName = "hattivatt";
          passwordCommand = "gopass cat Mails/disroot_contacts";
          collection = "contacts";
        };
      };
      imports = [
        inputs.self.modules.nixos.khard
      ];
    };
}
