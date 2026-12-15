{
  flake.modules.nixos.thecomet =
    { pkgs, inputs, ... }:
    {
      imports = with inputs.self.modules.nixos; [
        system-server
        systemd-boot
        preservation
        hermes
        cwa
        koinsight
        kinoboxd
        campaign-bot
        commonbudget
        actualbudget
        mtproxy
        mytracker
      ];
      boot = {
        kernel.sysctl = {
          "vm.swappiness" = 180;
        };
        initrd.availableKernelModules = [
          "virtio_pci"
          "virtio_blk"
          "virtio_scsi"
          "virtio_net"
        ];
      };
      environment.etc."machine-id".text = "159215926431405f8d36f0817ff2dac9";
      zramSwap.enable = true;
      programs.gnupg.agent = {
        enable = true;
        pinentryPackage = with pkgs; pinentry-tty;
      };
      services.openssh = {
        enable = true;
        ports = [ 30232 ];
        settings = {
          PasswordAuthentication = false;
          KbdInteractiveAuthentication = false;
          PermitRootLogin = "no";
          LoginGraceTime = 20;
          MaxStartups = "30:30:100";
        };
      };
      services.syncthing.settings.folders."/var/lib/gadgetbridge-export" = {
        id = "w4o7s-4vbvw";
        label = "Gadgetbridge";
        type = "receiveonly";
        devices = [ "Pixel 9" ];
        ignorePerms = true;
      };
      sops = {
        defaultSopsFile = "${inputs.secrets}/server.yaml";
      };
      time.timeZone = "Asia/Kuala_Lumpur";
      services.qemuGuest.enable = true;
      networking.nftables.enable = true;
      security.sudo = {
        wheelNeedsPassword = false;
      };
      networking = {
        hostName = "thecomet";
        useNetworkd = true;
        usePredictableInterfaceNames = false;
      };
      systemd.network.networks."10-eth0" = {
        matchConfig.Name = "eth0";
        address = [
          "203.25.119.37/24"
          "2403:2c81:2000:2143::a/64"
        ];
        routes = [
          { Gateway = "203.25.119.1"; }
          {
            Gateway = "2403:2c81:2000::1";
            GatewayOnLink = true;
          }
        ];
        networkConfig.IPv6AcceptRA = false;
      };
    };
}
