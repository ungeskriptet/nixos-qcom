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
in
{
  imports = [ "${modulesPath}/image/repart.nix" ];

  boot = {
    loader.grub.enable = false;
    initrd.systemd.repart.enable = true;
  };

  image.repart = {
    name = "xiaomi-surya-image";
    split = false;
    sectorSize = 4096;
    partitions = {
      "10-esp" = {
        contents = {
          "/EFI/BOOT/BOOT${pkgs.stdenv.hostPlatform.efiArch}.EFI".source =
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
          SizeMinBytes = "512M";
          SizeMaxBytes = "512M";
        };
      };
      "20-root" = {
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
    };
    compression = {
      enable = true;
      algorithm = "zstd";
    };
  };
}
