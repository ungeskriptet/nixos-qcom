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
        hexagonrpcd = nixpkgs.legacyPackages.${system}.callPackage ./pkgs/hexagonrpcd.nix { };
        qrtr = nixpkgs.legacyPackages.${system}.callPackage ./pkgs/qrtr.nix { };
        reboot-mode = nixpkgs.legacyPackages.${system}.callPackage ./pkgs/reboot-mode.nix { };
        rmtfs = nixpkgs.legacyPackages.${system}.callPackage ./pkgs/rmtfs.nix { };
        tqftpserv = nixpkgs.legacyPackages.${system}.callPackage ./pkgs/tqftpserv.nix { };
        xiaomi-surya = nixpkgs.legacyPackages.${system}.callPackage ./pkgs/xiaomi/surya {
          inherit (inputs.self) nixosConfigurations;
        };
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
