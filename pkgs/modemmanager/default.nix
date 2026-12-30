{
  lib,
  callPackage,
  modemmanager,
  fetchFromGitLab,
  libqmi-prev,
}:
modemmanager.overrideAttrs (prev: {
  version = "1.25.95-unstable-2026-11-17";

  src = fetchFromGitLab {
    domain = "gitlab.freedesktop.org";
    owner = "mobile-broadband";
    repo = "ModemManager";
    rev = "2c0ecd73fc024f3f906a38b4490f31bee65b437e";
    hash = "sha256-+a3eAFMO8ToOqAt3UdSsz2+frtctzLB+i+46/p5talc=";
  };

  buildInputs = (lib.filter (x: x != libqmi-prev) prev.buildInputs) ++ [
    (callPackage ../libqmi { })
  ];
})
