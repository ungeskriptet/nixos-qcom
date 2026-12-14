{
  lib,
  pkgs,
  pkgsCross,
  fetchFromGitLab,
  fetchurl,
  ...
}@args:
let
  version = "7.3.7";
  modDirVersion = "7.3.7-sdm670";

  buildPkgs = if pkgs.stdenv.system == "aarch64-linux" then pkgs else pkgsCross.aarch64-multiplatform;
in
buildPkgs.buildLinux (
  args
  // {
    pname = "linux-sdm670";
    inherit version modDirVersion;

    src = fetchFromGitLab {
      owner = "sdm670-mainline";
      repo = "linux";
      tag = "sdm670-v${version}";
      hash = "sha256-kBQQPYs25joEj84wFmv7twy/y9PCGu0DIVZgfO2ulL4=";
      postFetch = ''
        cp ${
          fetchurl {
            url = "https://gitlab.nura.eco/nura/pmaports/-/raw/9b7d7f865c665f0b646cc60151f7eff8a0b83d03/device/community/linux-postmarketos-qcom-sdm670/config-postmarketos-qcom-sdm670.aarch64";
            hash = "sha256-pFEf3rDydPWqDYM2zIJZtbGjm2K+CWuNsUYJLvOO99M=";
          }
        } "$out"/arch/arm64/configs/sdm670_defconfig
        substituteInPlace "$out"/arch/arm64/configs/sdm670_defconfig \
          --replace-fail 'CONFIG_RTC_SYSTOHC_DEVICE="rtc0"' '# CONFIG_RTC_SYSTOHC is not set' \
          --replace-fail 'CONFIG_RTC_SYSTOHC=y' 'CONFIG_RTC_SYSTOHC=n'
      '';
    };

    autoModules = false;
    ignoreConfigErrors = true;
    enableCommonConfig = false;
    defconfig = lib.concatStringsSep " " [
      "sdm670_defconfig"
    ];

    extraMeta = {
      platforms = [ "aarch64-linux" ];
      maintainers = [ lib.maintainers.ungeskriptet ];
    };
  }
)
// (args.argsOverride or { })
