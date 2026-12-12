{
  stdenvNoCC,
  fetchurl,
  fetchpatch,
  fetchFromGitHub,
  fetchFromGitLab,
  callPackage,
  hexagonrpc,
}:
let
  pil-squasher = callPackage ../../pil-squasher.nix { };
  muppetsRev = "c631f0f2aa24ea60cfb505d327cd4ae56ca27f16";
  modemFwRev = "34bbe2c27f35537f13747c9eba67ece6ae141806";
  mountMatrixPatchRev = "8564693e9f479f849c529618037ea41be008389a";
  acdbRev = "a1cd8bf2603569b8b3b450b9d7b5b595eb549df0";
  acdbData = fetchurl {
    url = "https://raw.githubusercontent.com/LineageOS/android_device_google_bonito/${acdbRev}/acdbdata/OEM/sdm670-intcodec-s4-snd-card/Global_cal.acdb";
    hash = "sha256-Uiih7UkdPHRS1nwczNvdlcCLwpgvUA2hXVTnV4EIlWo=";
  };
  mountMatrixPatch = fetchpatch {
    url = "https://gitlab.nura.eco/nura/pmaports/-/raw/${mountMatrixPatchRev}/device/community/firmware-google-sargo/0001-sargo-set-mount-matrix.patch";
    hash = "sha256-YRzjPeHnGHxKoYe5GuDKcPUk4KTHyZVCHuewLmk83YM=";
  };
in
stdenvNoCC.mkDerivation {
  pname = "firmware-google-sargo";
  version = "0-unstable-2026-12-06";

  srcs = [
    (fetchFromGitHub {
      name = "muppets-sargo";
      owner = "TheMuppets";
      repo = "proprietary_vendor_google_sargo";
      rev = muppetsRev;
      hash = "sha256-hvJPQLr2N9iX8bSpnp5pHFn01TBB6ktGGwBvj4Ot8lg=";
    })
    (fetchFromGitLab {
      name = "modem-sargo";
      owner = "flamingradian";
      repo = "firmware-google-sargo-modem";
      rev = modemFwRev;
      hash = "sha256-OBNX5cXWQrHx+dI1GJSNd+aBPr/KSxH+XtgAlVjf1Ms=";
    })
  ];

  sourceRoot = ".";

  outputs = [
    "out"
    "hexagon"
  ];

  nativeBuildInputs = [
    pil-squasher
    hexagonrpc.tools
  ];

  dontFixup = true;

  postPatch = ''
    patch -p1 -d muppets-sargo < ${mountMatrixPatch}
  '';

  buildPhase = ''
    runHook preBuild

    pil-squasher a615_zap.mbn \
      muppets-sargo/proprietary/vendor/firmware/a615_zap.mdt
    pil-squasher ipa_fws.mbn \
      muppets-sargo/proprietary/vendor/firmware/ipa_fws.mdt

    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall

    install -Dm644 a615_zap.mbn \
      "$out"/lib/firmware/qcom/sdm670/sargo/a615_zap.mbn
    install -Dm644 ipa_fws.mbn \
      "$out"/lib/firmware/qcom/sdm670/sargo/ipa_fws.mbn

    install -Dm644 muppets-sargo/proprietary/vendor/firmware/adsp.mbn \
      "$out"/lib/firmware/qcom/sdm670/sargo/adsp.mbn
    install -Dm644 muppets-sargo/proprietary/vendor/firmware/adspr.jsn \
      "$out"/lib/firmware/qcom/sdm670/sargo/adspr.jsn
    install -Dm644 muppets-sargo/proprietary/vendor/firmware/adspua.jsn \
      "$out"/lib/firmware/qcom/sdm670/sargo/adspua.jsn
    install -Dm644 muppets-sargo/proprietary/vendor/firmware/cdsp.mbn \
      "$out"/lib/firmware/qcom/sdm670/sargo/cdsp.mbn
    install -Dm644 muppets-sargo/proprietary/vendor/firmware/cdspr.jsn \
      "$out"/lib/firmware/qcom/sdm670/sargo/cdspr.jsn
    install -Dm644 muppets-sargo/proprietary/vendor/firmware/modemuw.jsn \
      "$out"/lib/firmware/qcom/sdm670/sargo/modemuw.jsn
    install -Dm644 muppets-sargo/proprietary/vendor/firmware/venus.mbn \
      "$out"/lib/firmware/qcom/sdm670/sargo/venus.mbn
    install -Dm644 muppets-sargo/proprietary/vendor/firmware/wlanmdsp.mbn \
      "$out"/lib/firmware/qcom/sdm670/sargo/wlanmdsp.mbn

    install -Dm644 modem-sargo/modemfw/mba.mbn \
      "$out"/lib/firmware/qcom/sdm670/sargo/mba.mbn
    install -Dm644 modem-sargo/modemfw/modem.mbn \
      "$out"/lib/firmware/qcom/sdm670/sargo/modem.mbn
    install -Dm644 modem-sargo/modemfw/modemr.jsn \
      "$out"/lib/firmware/qcom/sdm670/sargo/modemr.jsn

    mkdir -p "$hexagon"/share/qcom/sdm670/Google/sargo/sensors/registry
    sscregistrygen -p OEM -s 336 \
      muppets-sargo/proprietary/vendor/etc/sensors/config \
      "$hexagon"/share/qcom/sdm670/Google/sargo/sensors/registry

    ln -s sargo "$hexagon"/share/qcom/sdm670/Google/bonito
    ln -s sargo "$hexagon"/share/qcom/sdm670/Google/b4s4-sdm670

    install -Dm644 ${acdbData} "$out"/lib/firmware/qcom/sdm670/sargo/Global_cal.acdb

    runHook postInstall
  '';
}
