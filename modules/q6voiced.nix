{
  lib,
  pkgs,
  config,
  ...
}:
let
  cfg = config.services.q6voiced;
  configFile = pkgs.writeText "q6voiced.conf" (
    lib.concatMapAttrsStringSep "\n" (n: v: n + "=" + v) cfg.config
  );
in
{
  options.services.q6voiced = {
    enable = lib.mkEnableOption "q6voiced";
    config = lib.mkOption {
      type = lib.types.attrsOf lib.types.str;
      description = ''
        Configuration for q6voiced.
      '';
      default = { };
    };
  };
  config = lib.mkIf cfg.enable {
    environment.etc."q6voiced/q6voiced.conf".source = configFile;
    systemd = {
      packages = with pkgs; [ q6voiced ];
      services = {
        q6voiced = {
          wantedBy = [ "multi-user.target" ];
        };
      };
    };
  };
}
