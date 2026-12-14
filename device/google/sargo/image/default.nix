{
  lib,
  pkgs,
  config,
  inputs,
  ...
}:
{
  imports = [
    ./repart.nix
  ];

  options.nixos-qcom = {
    image = lib.mkOption {
      type = lib.types.package;
      internal = true;
      readOnly = true;
      description = ''
        The rootfs image.
      '';
    };
    bootloader = lib.mkOption {
      type = lib.types.package;
      internal = true;
      readOnly = true;
      description = ''
        The bootloader image.
      '';
    };
    flasher = lib.mkOption {
      type = lib.types.package;
      internal = true;
      readOnly = true;
      description = ''
        Script to flash NixOS.
      '';
    };
  };

  config = {
    nixos-qcom = {
      image = pkgs.stdenvNoCC.mkDerivation {
        name = "google-sargo-image";

        nativeBuildInputs = with pkgs; [ android-tools ];

        buildCommand = ''
          mkdir -p "$out"
          img2simg ${config.image.repart.image}/google-sargo-image.raw "$out"/google-sargo-rootfs.img
        '';
      };

      bootloader = inputs.self.packages.${pkgs.stdenvNoCC.hostPlatform.system}.google-sargo-uboot;

      flasher = pkgs.writeShellApplication {
        name = "google-sargo-flasher";
        runtimeInputs = with pkgs; [ android-tools ];
        text = ''
          fastboot flash boot ${config.nixos-qcom.bootloader}/u-boot.img \
            flash userdata ${config.nixos-qcom.image}/google-sargo-rootfs.img \
            reboot
        '';
      };
    };
  };
}
