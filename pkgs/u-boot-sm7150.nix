{
  lib,
  pkgs,
  pkgsCross,
  fetchFromGitLab,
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
  version = "2026.01";

  src = fetchFromGitLab {
    domain = "gitlab.postmarketos.org";
    owner = "tauchgang";
    repo = "u-boot";
    rev = "release/v2026.01";
    hash = "sha256-7I2B9hU1uexJxmJOivn1TY3bK9iOOw0KtN4bsI3+4Sw=";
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
