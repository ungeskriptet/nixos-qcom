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
        # Regular packges
        hexagonrpcd = nixpkgs.legacyPackages.${system}.callPackage ./pkgs/hexagonrpcd.nix { };
        qrtr = nixpkgs.legacyPackages.${system}.callPackage ./pkgs/qrtr.nix { };
        reboot-mode = nixpkgs.legacyPackages.${system}.callPackage ./pkgs/reboot-mode.nix { };
        rmtfs = nixpkgs.legacyPackages.${system}.callPackage ./pkgs/rmtfs.nix { };
        tqftpserv = nixpkgs.legacyPackages.${system}.callPackage ./pkgs/tqftpserv.nix { };
        # Devices
        xiaomi-surya-huaxing = nixpkgs.legacyPackages.${system}.callPackage ./pkgs/xiaomi/surya {
          inherit (inputs.self) nixosConfigurations;
          variant = "huaxing";
        };
        xiaomi-surya-tianma = nixpkgs.legacyPackages.${system}.callPackage ./pkgs/xiaomi/surya {
          inherit (inputs.self) nixosConfigurations;
          variant = "tianma";
        };
      });

      nixosConfigurations.xiaomi-surya-huaxing = nixpkgs.lib.nixosSystem {
        specialArgs = { inherit inputs; };
        system = "aarch64-linux";
        modules = [
          ./device/xiaomi/surya
          { hardware.deviceTree.name = "qcom/sm7150-xiaomi-surya-huaxing.dtb"; }
        ];
      };

      nixosConfigurations.xiaomi-surya-huaxing-minimal = nixpkgs.lib.nixosSystem {
        specialArgs = { inherit inputs; };
        system = "aarch64-linux";
        modules = [
          ./device/xiaomi/surya/base.nix
          { hardware.deviceTree.name = "qcom/sm7150-xiaomi-surya-huaxing.dtb"; }
        ];
      };

      nixosConfigurations.xiaomi-surya-huaxing-minimal-cross = nixpkgs.lib.nixosSystem {
        specialArgs = { inherit inputs; };
        modules = [
          ./device/xiaomi/surya/base.nix
          {
            hardware.deviceTree.name = "qcom/sm7150-xiaomi-surya-huaxing.dtb";
            nixpkgs.buildPlatform = "x86_64-linux";
            nixpkgs.hostPlatform = "aarch64-linux";
          }
        ];
      };

      nixosConfigurations.xiaomi-surya-tianma = nixpkgs.lib.nixosSystem {
        specialArgs = { inherit inputs; };
        system = "aarch64-linux";
        modules = [
          ./device/xiaomi/surya
          { hardware.deviceTree.name = "qcom/sm7150-xiaomi-surya-tianma.dtb"; }
        ];
      };

      nixosConfigurations.xiaomi-surya-tianma-minimal = nixpkgs.lib.nixosSystem {
        specialArgs = { inherit inputs; };
        system = "aarch64-linux";
        modules = [
          ./device/xiaomi/surya/base.nix
          { hardware.deviceTree.name = "qcom/sm7150-xiaomi-surya-tianma.dtb"; }
        ];
      };

      nixosConfigurations.xiaomi-surya-tianma-minimal-cross = nixpkgs.lib.nixosSystem {
        specialArgs = { inherit inputs; };
        modules = [
          ./device/xiaomi/surya/base.nix
          {
            hardware.deviceTree.name = "qcom/sm7150-xiaomi-surya-tianma.dtb";
            nixpkgs.buildPlatform = "x86_64-linux";
            nixpkgs.hostPlatform = "aarch64-linux";
          }
        ];
      };

      formatter = forAllSystems (system: nixpkgs.legacyPackages.${system}.nixfmt-tree);
    };
}
