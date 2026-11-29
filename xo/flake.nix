{
  description = "NixOS for the OLPC XO-1";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";

  outputs = { self, nixpkgs }: {
    nixosConfigurations.xo = nixpkgs.lib.nixosSystem {
      # change when fork!
      specialArgs.owner = {
        name = "jade";
        sshKeys = [ "ssh-ed25519 AAAA... jade" ];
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
