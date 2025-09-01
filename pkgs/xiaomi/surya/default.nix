{
  stdenvNoCC,
  callPackage,
  nixosConfigurations,
}:
let
  nixosConfig =
    if stdenvNoCC.system == "aarch64-linux" then
      nixosConfigurations.sm7150.config.system.build.image
    else
      nixosConfigurations.sm7150-cross.config.system.build.image;
in
stdenvNoCC.mkDerivation {
  name = "xiaomi-surya";

  dontUnpack = true;
  dontPatch = true;
  dontConfigure = true;
  dontBuild = true;
  dontFixup = true;

  installPhase = ''
    runHook preInstall
    mkdir -p $out
    cp ${
      callPackage ../../u-boot-sm7150.nix { dtb = "qcom/sm7150-xiaomi-surya-huaxing"; }
    }/u-boot.img $out/u-boot-huaxing.img
    cp ${
      callPackage ../../u-boot-sm7150.nix { dtb = "qcom/sm7150-xiaomi-surya-tianma"; }
    }/u-boot.img $out/u-boot-tianma.img
    cp ${nixosConfig}/image.boot.raw $out/nixos-boot.img
    cp ${nixosConfig}/image.root.raw $out/nixos-root.img
    runHook postInstall
  '';
}
