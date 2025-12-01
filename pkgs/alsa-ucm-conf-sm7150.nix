{ stdenvNoCC, fetchFromGitHub }:
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "alsa-ucm-conf-sm7150";
  version = "0-unstable-2025-10-26";

  src = fetchFromGitHub {
    owner = "sm7150-mainline";
    repo = "alsa-ucm-conf";
    rev = "06a1b66670bade6959eac9af84358aba7f65f9f2";
    hash = "sha256-f/2yKzaitGRmtYo4EU6pUm9q/+VLVQ1nkGxdwcOmK/M=";
  };

  installPhase = ''
    runHook preInstall

    mkdir -p $out/share/alsa
    cp -r ucm2 $out/share/alsa

    runHook postInstall
  '';
})
