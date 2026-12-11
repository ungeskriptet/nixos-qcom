{
  lib,
  stdenv,
  fetchFromGitLab,
  makeWrapper,
  coreutils,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "swclock-offset";
  version = "0.3.0";

  src = fetchFromGitLab {
    domain = "gitlab.nura.eco";
    owner = "nura";
    repo = "swclock-offset";
    tag = finalAttrs.version;
    hash = "sha256-4iVSua0UJuom0QxZNVUHo8lD3Pcke6CoHIozaG9JO3c=";
  };

  dontBuild = true;

  nativeBuildInputs = [ makeWrapper ];

  installFlags = [
    "prefix=$(out)"
  ];

  installTargets = [
    "bin"
    "systemd"
  ];

  postInstall = ''
    find "$out" -executable -and -type f | while read path; do
      wrapProgram "$path" --prefix PATH : ${lib.makeBinPath [ coreutils ]}
    done
  '';

  meta = {
    description = "Save and restore time on devices with read-only real-time clocks";
    homepage = "https://gitlab.nura.eco/nura/swclock-offset";
    platform = lib.platforms.linux;
    license = lib.licenses.gpl3Plus;
    maintainers = with lib.maintainers; [ ungeskriptet ];
    mainProgram = "swclock-offset-boot";
  };
})
