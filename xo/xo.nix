{ config, lib, pkgs, modulesPath, owner, ... }:

{
  imports = [
    "${modulesPath}/installer/sd-card/sd-image.nix"
    "${modulesPath}/profiles/minimal.nix"
    ./desktop.nix
  ];

  # p1 is FAT "FIRMWARE" (/boot stuff and  olpc.fth), p2 is ext4 root (autoexpand)
  sdImage = {
    firmwareSize = 128; # MiB
    populateFirmwareCommands = ''
      ${config.system.build.olpcBootInstall} ${config.system.build.toplevel} firmware
    '';
    populateRootCommands = "";
  };
  fileSystems."/boot/firmware".options = lib.mkForce [ "nofail" ];

  boot.kernelPackages = pkgs.linuxPackages;
  boot.kernelPatches = [{
    name = "olpc-xo1";
    patch = null;
    structuredExtraConfig = with lib.kernel; {
      MGEODE_LX = yes;

      OLPC = yes;
      OLPC_XO1_PM = yes;
      OLPC_XO1_RTC = yes;
      OLPC_XO1_SCI = yes;
      BATTERY_OLPC = yes;
      MOUSE_PS2_OLPC = yes;

      MFD_CS5535 = yes;
      GPIO_CS5535 = yes;
      CS5535_MFGPT = yes;
      CS5535_CLOCK_EVENT_SRC = yes;
      SND_CS5535AUDIO = module;

      FB_GEODE = yes;
      FB_GEODE_LX = yes;
      FB_OLPC_DCON = option yes;

      MMC_SDHCI_PCI = module;
      MTD_NAND_CAFE = option module;
      LIBERTAS = module;
      LIBERTAS_USB = module;
      
      TCP_AO = lib.mkForce unset;
    };
  }];

  boot.kernelParams = [ "console=tty0" "fbcon=font:SUN12x22" ];
  boot.initrd.includeDefaultModules = false; 
  boot.initrd.availableKernelModules = [
    "sdhci" "sdhci_pci" "mmc_block" "usb_storage" "uas" "ehci_pci" "ohci_pci" "vfat" "nls_cp437" "nls_iso8859_1"
  ];

  hardware.firmware = [
    (pkgs.runCommand "libertas-firmware" { } ''
      mkdir -p $out/lib/firmware
      cp -rL ${pkgs.linux-firmware}/lib/firmware/libertas $out/lib/firmware/
    '')
  ];

  boot.zswap = {
    enable = true;
    compressor = "lz4";
    maxPoolPercent = 30;
  };
  swapDevices = [{ device = "/var/swapfile"; size = 1024; }];
  boot.kernel.sysctl."vm.swappiness" = 100; 
  boot.tmp.useTmpfs = false;
  documentation.enable = false;
  system.disableInstallerTools = true;
  hardware.enableAllHardware = lib.mkForce false;

  nix.settings = {
    max-jobs = 0;
    experimental-features = [ "nix-command" "flakes" ];
    substituters = [ "https://nixo.jaiden.sh" ];
    trusted-public-keys = [ "nixo.jaiden.sh-1:c0pBG8ufa9tS1/0su7rVJfviFMdiE3f0senfgOvc/P0=" ]; 
  };
  nix.gc = { automatic = true; options = "--delete-older-than 3d"; };

  networking.hostName = "xo";
  networking.wireless = {
    enable = true; 
    allowAuxiliaryImperativeNetworks = true;
    userControlled = true;
  };
  
services.openssh = {
    enable = true;
    settings = {
      PasswordAuthentication = false;
      KbdInteractiveAuthentication = false;
      PermitRootLogin = "no";
    };
    
  };  services.avahi = {
    enable = true;
    nssmdns4 = true;
    settings.publish = { disable-publishing = false; publish-addresses = true; };
  };

  users.users.${owner.name} = {
    isNormalUser = true;
    extraGroups = [ "wheel" ];
    initialPassword = "CHANGEME";
    openssh.authorizedKeys.keys = owner.sshKeys;
  };
 
  security.sudo.wheelNeedsPassword = false;

  console = {
    earlySetup = true;
    packages = [ pkgs.terminus_font ];
    font = "ter-v24n"; 
  };

  environment.systemPackages = with pkgs; [ htop tmux git micro ];

  system.stateVersion = "26.11";
}
