{ inputs, ... }:
{
  flake.modules.nixos.thevalley =
    { pkgs, ... }:
    let
      resolvectl = "${pkgs.systemd}/bin/resolvectl";
    in
    {
      imports = with inputs.self.modules.nixos; [
        system-desktop
        systemd-boot
        bluetooth
        networkmanager
        preservation
        virt-manager
        work
        keys
        accounts
      ];
      boot = {
        kernelPackages = pkgs.linuxPackages_zen;
        zswap.enable = true;
        kernel.sysctl = {
          "vm.swappiness" = 180;
          "net.ipv4.tcp_ecn" = "1";
        };
      };
      time.timeZone = "Asia/Kuala_Lumpur";
      networking.hostName = "thevalley";
      networking.firewall.allowedTCPPorts = [ 8080 ];
      programs.appimage = {
        enable = true;
        binfmt = true;
      };
      programs.gnupg.agent = {
        enable = true;
        pinentryPackage = with pkgs; pinentry-qt;
      };
      services = {
        upower.enable = true;
        # pppd.enable = true;
      };
      security.sudo.extraConfig = ''
        Defaults pwfeedback
        Defaults lecture=never
      '';
      fonts.packages = with pkgs; [
        local.fast-font
      ];
      environment.etc."ppp/ip-up" = {
        mode = "0755";
        text = ''
          #!${pkgs.bash}/bin/bash
          # args: iface tty speed local-ip remote-ip ipparam
          # DNS1/DNS2 выставляет pppd при usepeerdns
          [ -n "$DNS1" ] && ${resolvectl} dns "$1" $DNS1 $DNS2
          ${resolvectl} domain "$1" "~zvq.me"
          ${resolvectl} default-route "$1" true
          ${resolvectl} dnsovertls "$1" off
          ${resolvectl} dnssec "$1" no
        '';
      };
      environment.etc."ppp/ip-down" = {
        mode = "0755";
        text = ''
          #!${pkgs.bash}/bin/bash
          ${resolvectl} revert "$1"
        '';
      };
    };
}
