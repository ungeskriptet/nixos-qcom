{
  nixConfig = {
    extra-substituters = [
      "https://nixos-qcom.cachix.org"
    ];
    extra-trusted-public-keys = [
      "nixos-qcom.cachix.org-1:2YwvANiYiG36uCx78uT+86BVyZNEwfSPI8McyI+n6W0="
    ];
  };

  inputs = {
    nixpkgs.url = "github:ungeskriptet/nixpkgs/bootctl-env";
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
        reboot-mode = nixpkgs.legacyPackages.${system}.callPackage ./pkgs/reboot-mode.nix { };
        stevia = nixpkgs.legacyPackages.${system}.callPackage ./pkgs/stevia.nix { };
        swclock-offset = nixpkgs.legacyPackages.${system}.callPackage ./pkgs/swclock-offset.nix { };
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
