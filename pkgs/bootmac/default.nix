{
  lib,
  stdenv,
  fetchFromGitLab,
  makeWrapper,
  bluez,
  coreutils,
  gawk,
  gnugrep,
  gnused,
  iproute2,
  meson,
  ninja,
  util-linux,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "bootmac";
  version = "0.7.1";

  src = fetchFromGitLab {
    domain = "gitlab.nura.eco";
    owner = "nura";
    repo = "bootmac";
    tag = "v${finalAttrs.version}";
    hash = "sha256-GWvZUC8LKPpOWt1oCr93JHg5+W+0CCiYT63VhpSH1ko=";
  };

  patches = [
    ./0001-systemd-set-ExecStart-based-on-bindir.patch
    ./0002-udev-set-RUN-based-on-bindir.patch
  ];

  mesonFlags = [
    (lib.mesonBool "systemd_units" true)
  ];

  strictDeps = true;

  nativeBuildInputs = [
    makeWrapper
    meson
    ninja
  ];

  postFixup = ''
    wrapProgram "$out"/bin/bootmac \
      --prefix PATH : ${
        lib.makeBinPath [
          bluez
          coreutils
          gawk
          gnugrep
          gnused
          iproute2
          util-linux
        ]
      }
  '';

  meta = {
    description = "Configures the MAC addresses of WLAN and Bluetooth interfaces at boot";
    homepage = "https://gitlab.nura.eco/nura/bootmac";
    license = lib.licenses.gpl3Plus;
    maintainers = with lib.maintainers; [ ungeskriptet ];
    mainProgram = "bootmac";
  };
})
