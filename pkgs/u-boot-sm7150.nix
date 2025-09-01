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
  dtb,
}:
let
  buildPkgs = if pkgs.stdenv.system == "aarch64-linux" then pkgs else pkgsCross.aarch64-multiplatform;
in
buildPkgs.buildUBoot {
  version = "2025.10-rc2-unstable-2025-08-24";

  src = fetchFromGitHub {
    owner = "sm7150-mainline";
    repo = "u-boot";
    rev = "e9a42fd865feb3faad3057e4f3e3b88c29650ded";
    hash = "sha256-Dz5SDAaoOg7xKghYAD8RAeb0RZcXAnzPueUSlacf97A=";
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
    "CONFIG_DEFAULT_DEVICE_TREE=${dtb}"
  ];

  extraMeta.platforms = [ "aarch64-linux" ];

  preInstall = ''
    gzip -c u-boot-nodtb.bin > u-boot-nodtb.bin.gz
    cat u-boot-nodtb.bin.gz dts/upstream/src/arm64/${dtb}.dtb > uboot-dtb
    mkbootimg --base 0x0 --kernel_offset 0x8000 --pagesize 4096 --kernel uboot-dtb -o u-boot.img
  '';

  filesToInstall = [ "u-boot.img" ];
}
