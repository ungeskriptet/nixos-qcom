{
  lib,
  pkgs,
  config,
  modulesPath,
  ...
}:
let
  toplevel = config.system.build.toplevel;
  closureInfo = pkgs.buildPackages.closureInfo { rootPaths = toplevel; };
  efiArch = pkgs.stdenv.hostPlatform.efiArch;
in
{
  imports = [ "${modulesPath}/image/repart.nix" ];

  boot = {
    loader.grub.enable = false;
  };

  systemd = {
    repart = {
      enable = true;
      partitions = {
        "10-nixos" = {
          Type = "root";
          Label = "NIXOS_ROOT";
        };
        "20-nura" = {
          Type = "root";
          Label = "NURA_ROOT";
        };
      };
    };
  };

  image.repart = {
    enable = true;
    name = "google-sargo-image";
    split = false;
    sectorSize = 512;
    partitions = {
      "10-esp" = {
        contents = {
          "/EFI/BOOT/BOOT${lib.toUpper efiArch}.EFI".source =
            "${pkgs.systemd}/lib/systemd/boot/efi/systemd-boot${pkgs.stdenv.hostPlatform.efiArch}.efi";
          "/EFI/Linux/${config.system.boot.loader.ukiFile}".source =
            "${config.system.build.uki}/${config.system.boot.loader.ukiFile}";
          "/loader/loader.conf".source = pkgs.writeText "loader.conf" ''
            console-mode keep
            default nixos-*
            editor true
            timeout 5
          '';
        };
        repartConfig = {
          Type = "esp";
          Format = "vfat";
          Label = "ESP";
          SizeMinBytes = "1G";
          SizeMaxBytes = "1G";
        };
      };
      "20-nixos" = {
        storePaths = [ toplevel ];
        contents = {
          "/nix-path-registration".source = "${closureInfo}/registration";
        };
        repartConfig = {
          Type = "root";
          Format = "ext4";
          Minimize = "guess";
          Label = "NIXOS_ROOT";
        };
      };
      "30-nura" = {
        repartConfig = {
          Type = "root";
          Format = "ext4";
          Minimize = "guess";
          Label = "NURA_ROOT";
        };
      };
    };
    compression = {
      enable = false;
    };
  };
}
