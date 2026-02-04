{
  lib,
  rustPlatform,
  fetchFromGitLab,
  libevdev,
  pkg-config,
}:
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "hkdm";
  version = "0.3.1";

  src = fetchFromGitLab {
    domain = "gitlab.postmarketos.org";
    owner = "postmarketOS";
    repo = "hkdm";
    tag = finalAttrs.version;
    hash = "sha256-qUXddHVWAXcFAQ4rR5MxJyA53poX6Bj0yIALjkQGnVc=";
  };

  cargoHash = "sha256-MH1qVfgIJpISH3Bzs5jtZoPQ1sX8/BNqQLlT+291+II=";

  nativeBuildInputs = [ pkg-config ];

  buildInputs = [ libevdev ];

  meta = {
    description = "Simple hotkey daemon for mobile devices";
    homepage = "https://gitlab.postmarketos.org/postmarketOS/hkdm";
    license = lib.licenses.gpl3Plus;
    maintainers = with lib.maintainers; [ ungeskriptet ];
    mainProgram = "hkdm";
  };
})
