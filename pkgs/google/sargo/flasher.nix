{
  writeShellApplication,
  inputs,
  stdenvNoCC,
  android-tools,
}:
let
  uboot = inputs.self.packages.${stdenvNoCC.hostPlatform.system}.google-sargo-u-boot;
  repartImage = inputs.self.packages.${stdenvNoCC.hostPlatform.system}.google-sargo;
in
writeShellApplication {
  name = "google-sargo-flasher";
  runtimeInputs = [ android-tools ];
  text = ''
    fastboot flash boot ${uboot}/u-boot.img \
      flash userdata ${repartImage}/google-sargo-rootfs.img \
      reboot
  '';
}
