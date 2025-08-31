{
  lib,
  pkgs,
  pkgsCross,
  fetchFromGitHub,
  ...
}@args:
let
  version = "6.17.0_rc2";
  modDirVersion = "6.17.0-rc2-sm7150";

  buildPkgs = if pkgs.stdenv.system == "aarch64-linux" then pkgs else pkgsCross.aarch64-multiplatform;
in
buildPkgs.buildLinux (
  args
  // {
    pname = "linux-sm7150";
    inherit version modDirVersion;

    src = fetchFromGitHub {
      owner = "sm7150-mainline";
      repo = "linux";
      tag = "v${version}";
      hash = "sha256-+HOAoFbYs6mSeFT7RGgJmAkXHuNZoYU/cafsEek8esw=";
    };

    autoModules = false;
    ignoreConfigErrors = true;
    enableCommonConfig = false;
    defconfig = lib.concatStringsSep " " [
      "defconfig"
      "sm7150.config"
      "efi.config"
    ];

    extraMeta = {
      platforms = [ "aarch64-linux" ];
      maintainers = [ lib.maintainers.ungeskriptet ];
    };
  }
)
// (args.argsOverride or { })
