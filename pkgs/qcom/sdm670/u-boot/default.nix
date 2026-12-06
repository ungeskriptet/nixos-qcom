{
  lib,
  pkgs,
  pkgsCross,
  fetchFromGitLab,
  fetchpatch,
  bison,
  dtb,
  flex,
  gnutls,
  mkbootimg-osm0sis,
  openssl,
  xxd,
}:
let
  buildPkgs = if pkgs.stdenv.system == "aarch64-linux" then pkgs else pkgsCross.aarch64-multiplatform;
  version = "2026.10";
in
buildPkgs.buildUBoot {
  inherit version;

  src = fetchFromGitLab {
    domain = "git.u-boot-project.org";
    owner = "u-boot";
    repo = "u-boot";
    tag = "v${version}";
    hash = "sha256-BXIpyAY+uKSohrdG4BxAo0zq4CYmh2z9rFw1jA7Yu8s=";
  };

  patches = [
    (fetchpatch {
      url = "https://github.com/sm7150-mainline/u-boot/commit/f8c04469e8284aa2f1691a30aa3b7dc59fa0b8cd.patch";
      hash = "sha256-9QBjGpn3jZjmHf7hoHrkmsfhy0GJw+VQVB76a78IF38=";
    })
    ./mmc-subpartitions.patch
  ];

  nativeBuildInputs = [
    bison
    flex
    gnutls
    mkbootimg-osm0sis
    openssl
    xxd
  ];

  defconfig = lib.concatStringsSep " " [
    "qcom_defconfig"
    "qcom-phone.config"
  ];

  extraMakeFlags = [
    "CONFIG_DEFAULT_DEVICE_TREE=${dtb}"
    "CONFIG_CMD_SMBIOS=y"
    "CONFIG_BLKMAP=y"
    "CONFIG_CMD_BLKMAP=y"
    "CONFIG_CMD_UFETCH=y"
  ];

  extraMeta.platforms = [ "aarch64-linux" ];

  preInstall = ''
    gzip -c u-boot-nodtb.bin > u-boot-nodtb.bin.gz
    cat u-boot-nodtb.bin.gz dts/upstream/src/arm64/${dtb}.dtb > uboot-dtb
    mkbootimg --base 0x0 --kernel_offset 0x8000 --pagesize 4096 --kernel uboot-dtb -o u-boot.img
  '';

  filesToInstall = [ "u-boot.img" ];
}
