{
  stdenvNoCC,
  fetchFromGitLab,
  coreutils,
}:
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "alsa-ucm-conf-sdm670";
  version = "1.2.9-unstable-2026-12-01";

  src = fetchFromGitLab {
    owner = "sdm670-mainline";
    repo = "alsa-ucm-conf";
    rev = "1bc42b6e878b4ad807fa60f3a5da13d4801f6346";
    hash = "sha256-pJfDc6EO9FtgoJLMD2a06IqtrURmFGViIMBrOMnWT+U=";
  };

  installPhase = ''
    runHook preInstall

    substituteInPlace ucm2/lib/card-init.conf \
      --replace-fail "/bin/rm" "${coreutils}/bin/rm" \
      --replace-fail "/bin/mkdir" "${coreutils}/bin/mkdir"

    mkdir -p $out/share/alsa
    cp -r ucm2 $out/share/alsa

    runHook postInstall
  '';
})
