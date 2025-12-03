{
  lib,
  stdenv,
  fetchFromGitLab,
  makeWrapper,
  coreutils,
}:
stdenv.mkDerivation {
  pname = "swclock-offset";
  version = "2.6-unstable-2025-12-03";

  src = fetchFromGitLab {
    domain = "gitlab.postmarketos.org";
    owner = "ungeskriptet";
    repo = "swclock-offset";
    rev = "0cd87f6b1b687b71c4990722cac357f1c5ba4058";
    hash = "sha256-SO8PrSZ5/3g8lRprEVY0Rbao2XSwLpqprQ3hPtOuP70=";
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
    homepage = "https://gitlab.postmarketos.org/postmarketOS/swclock-offset";
    platform = lib.platforms.linux;
    license = lib.licenses.gpl3Plus;
    maintainers = with lib.maintainers; [ ungeskriptet ];
    mainProgram = "swclock-offset-boot";
  };
}
