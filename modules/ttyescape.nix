{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.services.ttyescape;
  togglevt = pkgs.stdenv.mkDerivation {
    pname = "ttyesacpe";
    version = "1.0.2-unstable-2023-03-07";
    src = pkgs.fetchFromGitLab {
      domain = "gitlab.postmarketos.org";
      owner = "postmarketOS";
      repo = "ttyescape";
      rev = "810a195f19f68e817d95da5169b1fc4f22242630";
      hash = "sha256-HUAxjUelCvMgS7zHMXI4vPbyUe+wBMpL23xjPRzIaWY=";
    };
    postPatch = ''
      substituteInPlace togglevt.sh \
        --replace-fail "chvt" "${lib.getExe' pkgs.kbd "chvt"}" \
        --replace-fail "killall" "${lib.getExe pkgs.killall}" \
        --replace-fail "setfont" "${lib.getExe' pkgs.kbd "setfont"}"
    '';
    installPhase = ''
      install -Dm755 togglevt.sh $out
    '';
  };
in
{
  imports = [
    ./hkdm.nix
  ];
  options.services.ttyescape = {
    enable = lib.mkEnableOption "TTYescape";
    settings = lib.mkOption {
      type =
        with lib.types;
        attrsOf (
          nullOr (oneOf [
            str
            path
            package
          ])
        );
      default = {
        FONT = "${pkgs.terminus_font}/share/consolefonts/ter-132b.psf.gz";
        KEYBOARD = lib.getExe' pkgs.buffybox "buffyboard";
      };
    };
  };
  config = lib.mkIf cfg.enable {
    environment.etc."conf.d/ttyescape.conf".text = lib.concatStringsSep "\n" (
      lib.mapAttrsToList (n: v: "${n}=\"${v}\"") cfg.settings
    );
    services.hkdm = {
      enable = true;
      settings = {
        events = [
          {
            name = "increment";
            command = "${togglevt} inc";
            event_type = "EV_KEY";
            key_state = "released";
            keys = [
              "KEY_VOLUMEDOWN"
              "KEY_POWER"
            ];
          }
          {
            name = "start";
            command = "${togglevt} start";
            event_type = "EV_KEY";
            key_state = "pressed";
            keys = [
              "KEY_VOLUMEDOWN"
            ];
          }
          {
            name = "reset";
            command = "${togglevt} reset";
            event_type = "EV_KEY";
            key_state = "released";
            keys = [
              "KEY_VOLUMEDOWN"
            ];
          }
        ];
      };
    };
  };
}
