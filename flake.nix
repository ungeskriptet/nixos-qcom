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
    nixpkgs.url = "github:ungeskriptet/nixpkgs/phosh-pkgs-testing";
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
        iio-sensor-proxy = nixpkgs.legacyPackages.${system}.callPackage ./pkgs/iio-sensor-proxy { };
        bitwardenpwa = nixpkgs.legacyPackages.${system}.callPackage ./pkgs/bitwardenpwa { };
        modemmanager = nixpkgs.legacyPackages.${system}.callPackage ./pkgs/modemmanager {
          libqmi-prev = nixpkgs.legacyPackages.${system}.libqmi;
        };
        libqmi = nixpkgs.legacyPackages.${system}.callPackage ./pkgs/libqmi { };
        alsa-ucm-conf-sdm670 =
          nixpkgs.legacyPackages.${system}.callPackage ./pkgs/qcom/sdm670/alsa-ucm-conf
            { };
        google-sargo-uboot = nixpkgs.legacyPackages.${system}.callPackage ./pkgs/qcom/sdm670/u-boot {
          dtb = "qcom/sdm670-google-sargo";
        };
      });

      nixosConfigurations = {
        google-sargo = nixpkgs.lib.nixosSystem {
          specialArgs = { inherit inputs; };
          system = "aarch64-linux";
          modules = [
            ./device/google/sargo
          ];
        };

        google-sargo-cross = nixpkgs.lib.nixosSystem {
          specialArgs = { inherit inputs; };
          modules = [
            ./device/google/sargo
            {
              nixpkgs.buildPlatform = "x86_64-linux";
              nixpkgs.hostPlatform = "aarch64-linux";
            }
          ];
        };

        google-sargo-minimal = nixpkgs.lib.nixosSystem {
          specialArgs = { inherit inputs; };
          system = "aarch64-linux";
          modules = [
            ./device/google/sargo/base.nix
          ];
        };

        google-sargo-minimal-cross = nixpkgs.lib.nixosSystem {
          specialArgs = { inherit inputs; };
          modules = [
            ./device/google/sargo/base.nix
            {
              nixpkgs.buildPlatform = "x86_64-linux";
              nixpkgs.hostPlatform = "aarch64-linux";
            }
          ];
        };
      };

      formatter = forAllSystems (system: nixpkgs.legacyPackages.${system}.nixfmt-tree);
    };
}
