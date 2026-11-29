{
  description = "public Nix cache + i686 builder";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";

  outputs = { self, nixpkgs }: {
    nixosConfigurations.nixo = nixpkgs.lib.nixosSystem {
      modules = [
        { nixpkgs.hostPlatform = "x86_64-linux"; }
        ./configuration.nix  
        ./cache.nix
      ];
    };
  };
}
