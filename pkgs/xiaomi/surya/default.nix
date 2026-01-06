{
  stdenvNoCC,
  nixosConfigurations,
  variant,
}:
let
  buildPlatform = stdenvNoCC.system;
  nixosConfig =
    if buildPlatform == "aarch64-linux" then
      nixosConfigurations."xiaomi-surya-${variant}-minimal".config.system.build.sdImage
    else if buildPlatform == "x86_64-linux" then
      nixosConfigurations."xiaomi-surya-${variant}-minimal-cross".config.system.build.sdImage
    else
      throw "Building on ${buildPlatform} is not supported yet. Please build on an aarch64-linux or x86_64-linux platform.";
in
stdenvNoCC.mkDerivation {
  name = "xiaomi-surya-${variant}";

  buildCommand = ''
    mkdir -p $out
    cp -s ${nixosConfig}/* $out
  '';
}
