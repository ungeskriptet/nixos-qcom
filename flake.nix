{
  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
  };

  outputs =
    {
      nixpkgs,
      ...
    }@inputs:
    let
      forAllSystems = nixpkgs.lib.genAttrs [
        "x86_64-linux"
        "aarch64-linux"
      ];
    in
    {
      packages = forAllSystems (system: {
        linux-sm7150 = nixpkgs.legacyPackages.${system}.callPackage ./pkgs/linux-sm7150.nix { };
        u-boot-sm7150 = nixpkgs.legacyPackages.${system}.callPackage ./pkgs/u-boot-sm7150.nix { };
        firmware-xiaomi-surya =
          nixpkgs.legacyPackages.${system}.callPackage ./pkgs/firmware/xiaomi/surya/package.nix
            { };
      });

      nixosConfigurations.sm7150 = nixpkgs.lib.nixosSystem {
        specialArgs = { inherit inputs; };
        system = "aarch64-linux";
        modules = [
          ./device/xiaomi/surya
        ];
      };

      nixosConfigurations.sm7150-cross = nixpkgs.lib.nixosSystem {
        specialArgs = { inherit inputs; };
        modules = [
          ./device/xiaomi/surya
          {
            nixpkgs.buildPlatform = "x86_64-linux";
            nixpkgs.hostPlatform = "aarch64-linux";
          }
        ];
      };

      formatter = forAllSystems (system: nixpkgs.legacyPackages.${system}.nixfmt-tree);
    };
}
