{
  bitwarden-desktop,
  findutils,
  firefox,
  lib,
  makeDesktopItem,
  runCommand,
  writeShellScript,
}:
let
  bitwardenPwa = runCommand "bitwardenpwa" { } ''
    mkdir -p "$out"
    cp -r ${./bitwardenpwa}/* "$out"
  '';
  autoconfig = runCommand "bitwardenpwa-autoconfig" { } ''
    export bitwardenPwaPath="${bitwardenPwa}"
    substituteAll ${./autoconfig.js} "$out"
  '';
in
(firefox.override (prev: {
  pname = "bitwardenpwa-runtime";
  extraPrefsFiles = [
    autoconfig
  ];
  extraPolicies = {
    ExtensionSettings = {
      # Bitwarden
      "{446900e4-71c2-419f-a6a7-df9c091e268b}" = {
        default_area = "navbar";
        installation_mode = "force_installed";
        private_browsing = true;
      };
    };
  };
})).overrideAttrs
  (
    prev:
    let
      binName = "bitwardenpwa";
    in
    {
      makeWrapperArgs = (prev.makeWrapperArgs or [ ]) ++ [
        "--run"
        "mkdir -p \${XDG_DATA_HOME:-\$HOME/.local/share}/bitwardenpwa"
        "--add-flags"
        "--profile \${XDG_DATA_HOME:-\$HOME/.local/share}/bitwardenpwa"
      ];

      desktopItem = makeDesktopItem {
        type = "Application";
        name = "bitwardenpwa";
        desktopName = "Bitwarden PWA";
        genericName = "Password Manager";
        exec = "${binName} --name bitwardenpwa %U";
        startupNotify = true;
        startupWMClass = "bitwardenpwa";
        terminal = false;
        icon = "bitwardenpwa";
        extraConfig = {
          X-Purism-FormFactor = "Workstation;Mobile;";
        };
      };

      buildCommand = (prev.buildCommand or "") + ''
        # Replace Firefox icon with Bitwarden icon
        rm -rf "$out"/share/icons
        cp -rL ${bitwarden-desktop}/share/icons "$out"/share
        chmod -R 755 "$out"/share/icons
        ${lib.getExe findutils} "$out/share/icons" -type f -name "bitwarden.png" \
          -exec ${writeShellScript "icon-rename" ''
            mv "$1" "''${1%.png}pwa.png"
          ''} {} \;
        mv "$out"/bin/firefox "$out"/bin/${binName}
      '';
    }
  )
