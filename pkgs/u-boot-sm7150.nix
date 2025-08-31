{
  lib,
  pkgs,
  pkgsCross,
  fetchFromGitHub,
  android-tools,
  bison,
  flex,
  gnutls,
  openssl,
  xxd,
}:
let
  buildPkgs = if pkgs.stdenv.system == "aarch64-linux" then pkgs else pkgsCross.aarch64-multiplatform;
in
buildPkgs.buildUBoot {
  version = "2025.10-rc2-unstable-2025-08-24";

  src = fetchFromGitHub {
    owner = "sm7150-mainline";
    repo = "u-boot";
    rev = "master";
    hash = "sha256-gMPNeOEZnlU92so2bzE2HwPksxiMrcIdf0eaDE35OYs=";
  };

  nativeBuildInputs = [
    android-tools
    bison
    flex
    gnutls
    openssl
    xxd
  ];

  defconfig = lib.concatStringsSep " " [
    "qcom_defconfig"
    "qcom-phone.config"
  ];

  extraMakeFlags = [
    "CONFIG_DEFAULT_DEVICE_TREE=qcom/sm7150-xiaomi-surya-huaxing"
  ];

  extraMeta.platforms = [ "aarch64-linux" ];

  preInstall = ''
    gzip -c u-boot-nodtb.bin > u-boot-nodtb.bin.gz
    cat u-boot-nodtb.bin.gz dts/upstream/src/arm64/qcom/sm7150-xiaomi-surya-huaxing.dtb > uboot-dtb
    mkbootimg --base 0x0 --kernel_offset 0x8000 --pagesize 4096 --kernel uboot-dtb -o u-boot.img
  '';

  filesToInstall = [ "u-boot.img" ];
}
