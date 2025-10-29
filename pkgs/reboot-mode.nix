{ stdenv, fetchFromGitLab }:
stdenv.mkDerivation (finalAttrs: {
  pname = "reboot-mode";
  version = "1.0.0";

  src = fetchFromGitLab {
    domain = "gitlab.postmarketos.org";
    owner = "postmarketOS";
    repo = "reboot-mode";
    tag = finalAttrs.version;
    hash = "sha256-+W40tbVFo6/3gw3lD58YP+phfbTnaqHpnwK+Uign22E=";
  };

  buildPhase = ''
    runHook preBuild

    cc reboot-mode.c -o reboot-mode.o -c
    cc reboot-mode.o -o reboot-mode

    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall

    install -Dm555 reboot-mode $out/bin/reboot-mode

    runHook postInstall
  '';
})
