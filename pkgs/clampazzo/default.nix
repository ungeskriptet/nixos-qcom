{
  lib,
  rustPlatform,
  fetchFromGitLab,
  just,
}:
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "clampazzo";
  version = "0.2.0";

  src = fetchFromGitLab {
    domain = "gitlab.nura.eco";
    owner = "nura";
    repo = "clampazzo";
    tag = finalAttrs.version;
    hash = "sha256-qDNiDwTzYd/0jZAIQbhYQIaDODrNAlXrmzFtBfADjfQ=";
  };

  cargoHash = "sha256-rtMV9UzjXwod85fS8VzzVXChirSDZVXbCO594BB/VZo=";

  patches = [ ./0001-dist-set-ExecStart-based-on-bindir.patch ];

  nativeBuildInputs = [
    just
  ];

  installPhase = ''
    runHook preInstall

    PREFIX="$out" just install

    runHook postInstall
  '';

  meta = {
    description = "Deamon for increasing responsiveness";
    homepage = "https://gitlab.nura.eco/nura/clampazzo";
    license = lib.licenses.gpl3Plus;
    maintainers = with lib.maintainers; [ ungeskriptet ];
    mainProgram = "clampazzo";
  };
})
