{ stdenvNoCC, fetchFromGitHub }:
stdenvNoCC.mkDerivation {
    pname = "firmware-xiaomi-surya";
    version = "0-unstable-2025-06-23";

    src = fetchFromGitHub {
        owner = "sm7150-mainline";
        repo = "firmware-xiaomi-surya";
        rev = "26ecffbe095b05e396872c8e6bb9e0fff09e25aa";
        hash = "sha256-6sofNcUQXRF8AagIOaJsPqXo0m1LivNXh8eVV1DCQXQ=";
    };

    dontBuild = true;
    dontFixup = true;

    installPhase = ''
        runHook preInstall
        cp -r $src $out
        runHook postInstall
    '';
}
