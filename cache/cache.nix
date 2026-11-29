{ config, lib, ... }:
{

  nix.settings.extra-platforms = [ "i686-linux" ];
  nix.settings.trusted-users = [ "root" "@wheel" ];
  nix.settings.experimental-features = [ "nix-command" "flakes" ];

  swapDevices = [{ device = "/var/swapfile"; size = 4096; }];

  nix.gc = { automatic = true; dates = "weekly"; options = "--delete-older-than 14d"; };

  services.harmonia.cache = {
    enable = true;
    signKeyPaths = [ "/var/lib/secrets/nixo-cache.key" ];
    settings.bind = "127.0.0.1:5000";
  };

  services.caddy = {
    enable = true;
    virtualHosts."nixo.jaiden.sh".extraConfig = ''
      reverse_proxy 127.0.0.1:5000
    '';
  };

  networking.nftables.enable = true;
  networking.firewall = {
    enable = true;
    allowedTCPPorts = [ 22 80 443 ];
    allowedUDPPorts = [ 443 ];      
    allowPing = true;
    logRefusedConnections = false;  
  };

  services.openssh = {
    enable = true;
    openFirewall = false; 
    settings = {
      PermitRootLogin = "no";
      PasswordAuthentication = false;
      KbdInteractiveAuthentication = false;
      AllowUsers = [ "jaiden" ];
      X11Forwarding = false;
      MaxAuthTries = 3;
      LoginGraceTime = 20;
      ClientAliveInterval = 300;
      ClientAliveCountMax = 2;
    };
  };

  users.users.jaiden = {
    isNormalUser = true;
    extraGroups = [ "wheel" ];
    openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIGThnNSuRdL8UhNsxshEr5iUcNvPxH1+qCnhtmDSMzfM sakura-stack"
    ];
  };

  security.sudo.wheelNeedsPassword = false;
}
