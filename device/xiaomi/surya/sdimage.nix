{
  config,
  lib,
  pkgs,
  ...
}:
let
  rootfsImage = pkgs.callPackage "${pkgs.path}/nixos/lib/make-ext4-fs.nix" {
    storePaths = [ config.system.build.toplevel ];
    volumeLabel = "NIXOS_ROOT";
  };
in
{
  system.build.sdImage = pkgs.callPackage (
    { stdenvNoCC }:
    stdenvNoCC.mkDerivation {
      name = "sdimage";

      nativeBuildInputs = with pkgs; [
        dosfstools
        libfaketime
        mtools
      ];

      buildCommand =
        let
          uboot = pkgs.callPackage ../../../pkgs/u-boot-sm7150.nix {
            dtb = lib.removeSuffix ".dtb" config.hardware.deviceTree.name;
          };
        in
        ''
          mkdir -p $out
          ln -s ${uboot}/u-boot.img $out/u-boot.img
          ln -s ${rootfsImage} $out/nixos-root.img

          # Create ESP with the size of the cache partition
          truncate -s 384M nixos-boot.img
          mkfs.vfat -n "ESP" -S 4096 nixos-boot.img
          mkdir -p esp
          cd esp

          # Install systemd-boot
          install -Dm444 \
            "${pkgs.systemd}/lib/systemd/boot/efi/systemd-boot${pkgs.stdenv.hostPlatform.efiArch}.efi" \
            "EFI/BOOT/BOOT${lib.toUpper pkgs.stdenv.hostPlatform.efiArch}.EFI"

          # Install unified kernel image
          install -Dm444 \
            "${config.system.build.uki}/${config.system.boot.loader.ukiFile}" \
            "EFI/Linux/${config.system.boot.loader.ukiFile}"

          # Install systemd-boot configuration
          install -Dm444 \
            "${pkgs.writeText "loader.conf" ''
              console-mode keep
              default nixos-*
              editor true
              timeout 5
            ''}" loader/loader.conf

          # Copy files and directories into nixos-boot.img
          for d in $(find . -type d -mindepth 1 | sort); do
            faketime "2000-01-01 00:00:00" mmd -i ../nixos-boot.img "::/$d"
          done
          for f in $(find . -type f | sort); do
            mcopy -pvm -i ../nixos-boot.img "$f" "::/$f"
          done
          cd ..

          mv nixos-boot.img $out/nixos-boot.img

          # Information for user
          echo ${lib.removeSuffix ".dtb" config.hardware.deviceTree.name} > $out/variant.txt
        '';
    }
  ) { };
}
