{
  lib,
  stdenv,
  fetchFromGitHub,
  callPackage,
  meson,
  ninja,
  pkg-config,
  systemd,
  zstd,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "tqftpserv";
  version = "1.1";

  src = fetchFromGitHub {
    owner = "linux-msm";
    repo = "tqftpserv";
    tag = "v${finalAttrs.version}";
    hash = "sha256-Djw2rx1FXYYPXs6Htq7jWcgeXFvfCUoeidKtYUvTqZU=";
  };

  nativeBuildInputs = [ meson ];

  buildInputs = [
    (callPackage ./qrtr.nix { })
    ninja
    pkg-config
    systemd
    zstd
  ];

  meta.mainProgram = "tqftpserv";
})
