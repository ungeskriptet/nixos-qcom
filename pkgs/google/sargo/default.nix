{
  stdenvNoCC,
  nixosConfigurations,
  android-tools,
}:
let
  buildPlatform = stdenvNoCC.system;
  repartImage =
    if buildPlatform == "aarch64-linux" then
      nixosConfigurations."google-sargo-minimal".config.image.repart.image
    else if buildPlatform == "x86_64-linux" then
      nixosConfigurations."google-sargo-minimal-cross".config.image.repart.image
    else
      throw "Building on ${buildPlatform} is not supported yet. Please build on an aarch64-linux or x86_64-linux platform.";
in
stdenvNoCC.mkDerivation {
  name = "google-sargo";

  nativeBuildInputs = [ android-tools ];

  buildCommand = ''
    mkdir -p "$out"
    img2simg ${repartImage}/google-sargo-image.raw "$out"/google-sargo-rootfs.img
  '';
}
