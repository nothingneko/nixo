{
  description = "NixOS for the OLPC XO-1";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";

  outputs = { self, nixpkgs }: {
    nixosConfigurations.xo = nixpkgs.lib.nixosSystem {
      # change when fork!
      specialArgs.owner = {
        name = "jaiden";
        sshKeys = [ "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIGThnNSuRdL8UhNsxshEr5iUcNvPxH1+qCnhtmDSMzfM sakura-stack" ];
      };
      modules = [
        { nixpkgs.hostPlatform = "i686-linux"; }
        ./olpc-boot.nix
        ./xo.nix
      ];
    };

    packages.x86_64-linux.sdImage =
      self.nixosConfigurations.xo.config.system.build.sdImage;
    packages.x86_64-linux.toplevel =
      self.nixosConfigurations.xo.config.system.build.toplevel;
  };
}
