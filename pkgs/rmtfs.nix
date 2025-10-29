{
  lib,
  stdenv,
  fetchFromGitHub,
  callPackage,
  udev,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "rmtfs";
  version = "1.1.1";

  src = fetchFromGitHub {
    owner = "linux-msm";
    repo = "rmtfs";
    tag = "v${finalAttrs.version}";
    hash = "sha256-ehd8SbKNOpyVoF9oc7e5uYmJOHI+Q6woLyvwO8hhKEc=";
  };

  buildInputs = [
    (callPackage ./qrtr.nix { })
    udev
  ];

  makeFlags = [
    "prefix=$(out)"
  ];

  meta.mainProgram = "rmtfs";
})
