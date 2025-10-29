{
  lib,
  stdenv,
  fetchFromGitHub,
  meson,
  ninja,
  pkg-config,
  systemd,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "qrtr";
  version = "1.1";

  src = fetchFromGitHub {
    owner = "linux-msm";
    repo = "qrtr";
    tag = "v${finalAttrs.version}";
    hash = "sha256-cPd7bd+S2uVILrFF797FwumPWBOJFDI4NvtoZ9HiWKM=";
  };

  nativeBuildInputs = [ meson ];

  buildInputs = [
    ninja
    pkg-config
    systemd
  ];
})
