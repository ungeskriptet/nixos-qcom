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
    nixpkgs.url = "github:NixOS/nixpkgs/9b932d9f4180e7c95c2d29cc7ec93bd7bc69bd8f";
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
        hkdm = nixpkgs.legacyPackages.${system}.callPackage ./pkgs/hkdm.nix { };
        swclock-offset = nixpkgs.legacyPackages.${system}.callPackage ./pkgs/swclock-offset.nix { };
        pil-squasher = nixpkgs.legacyPackages.${system}.callPackage ./pkgs/pil-squasher.nix { };
        msm-modem = nixpkgs.legacyPackages.${system}.callPackage ./pkgs/qcom/msm-modem { };
        clampazzo = nixpkgs.legacyPackages.${system}.callPackage ./pkgs/clampazzo { };
        hexagonrpc = nixpkgs.legacyPackages.${system}.callPackage ./pkgs/qcom/hexagonrpc.nix { };
        bootmac = nixpkgs.legacyPackages.${system}.callPackage ./pkgs/bootmac { };
        alsa-ucm-conf-sdm670 =
          nixpkgs.legacyPackages.${system}.callPackage ./pkgs/qcom/sdm670/alsa-ucm-conf
            { };
        # Devices
        xiaomi-surya-huaxing = nixpkgs.legacyPackages.${system}.callPackage ./pkgs/xiaomi/surya {
          inherit (inputs.self) nixosConfigurations;
          variant = "huaxing";
        };
        xiaomi-surya-tianma = nixpkgs.legacyPackages.${system}.callPackage ./pkgs/xiaomi/surya {
          inherit (inputs.self) nixosConfigurations;
          variant = "tianma";
        };
        google-sargo = nixpkgs.legacyPackages.${system}.callPackage ./pkgs/google/sargo {
          inherit (inputs.self) nixosConfigurations;
        };
        google-sargo-u-boot = nixpkgs.legacyPackages.${system}.callPackage ./pkgs/qcom/sdm670/u-boot {
          dtb = "qcom/sdm670-google-sargo";
        };
        google-sargo-flasher =
          nixpkgs.legacyPackages.${system}.callPackage ./pkgs/google/sargo/flasher.nix
            {
              inherit inputs;
            };
      });

      nixosConfigurations.google-sargo = nixpkgs.lib.nixosSystem {
        specialArgs = { inherit inputs; };
        system = "aarch64-linux";
        modules = [
          ./device/google/sargo
        ];
      };

      nixosConfigurations.google-sargo-cross = nixpkgs.lib.nixosSystem {
        specialArgs = { inherit inputs; };
        modules = [
          ./device/google/sargo
          {
            nixpkgs.buildPlatform = "x86_64-linux";
            nixpkgs.hostPlatform = "aarch64-linux";
          }
        ];
      };

      nixosConfigurations.google-sargo-minimal = nixpkgs.lib.nixosSystem {
        specialArgs = { inherit inputs; };
        system = "aarch64-linux";
        modules = [
          ./device/google/sargo/base.nix
        ];
      };

      nixosConfigurations.google-sargo-minimal-cross = nixpkgs.lib.nixosSystem {
        specialArgs = { inherit inputs; };
        modules = [
          ./device/google/sargo/base.nix
          {
            nixpkgs.buildPlatform = "x86_64-linux";
            nixpkgs.hostPlatform = "aarch64-linux";
          }
        ];
      };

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
