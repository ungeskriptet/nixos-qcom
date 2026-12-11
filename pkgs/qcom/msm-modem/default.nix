{
  lib,
  stdenv,
  fetchFromGitLab,
  makeWrapper,
  meson,
  ninja,
  libqmi,
  gawk,
  openrcSupport ? false,
  systemdSupport ? true,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "msm-modem";
  version = "13";

  src = fetchFromGitLab {
    domain = "gitlab.nura.eco";
    owner = "nura";
    repo = "msm-modem";
    tag = finalAttrs.version;
    hash = "sha256-kKDqYrd7yI3beS7kMVN+xqTBfNC4NTUgch2t/rDM9LE=";
  };

  __structuredAttrs = true;
  strictDeps = true;

  nativeBuildInputs = [
    makeWrapper
    meson
    ninja
  ];

  mesonFlags = [
    (lib.mesonBool "openrc" openrcSupport)
    (lib.mesonBool "systemd" systemdSupport)
  ];

  postFixup = ''
    wrapProgram "$out"/libexec/msm-modem-uim-selection \
      --prefix PATH : ${
        lib.makeBinPath [
          libqmi
          gawk
        ]
      }
  '';

  meta = {
    description = "Common support for Qualcomm MSM modems";
    homepage = "https://gitlab.nura.eco/nura/msm-modem";
    license = lib.licenses.gpl3Plus;
    maintainers = with lib.maintainers; [ ungeskriptet ];
  };
})
