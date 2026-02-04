{
  config,
  lib,
  pkgs,
  inputs,
  ...
}:
let
  hkdm = inputs.self.packages.${pkgs.stdenv.hostPlatform.system}.hkdm;
  cfg = config.services.hkdm;
  format = pkgs.formats.toml { };
  settings = format.generate "hkdm.toml" cfg.settings;
in
{
  options.services.hkdm = {
    enable = lib.mkEnableOption "HKDM";
    verbose = lib.mkEnableOption "verbose logging";
    settings = lib.mkOption {
      type = format.type;
      default = { };
      description = ''
        Configuration for HKDM.
      '';
      example = lib.literalExpression ''
        {
          events = [
            {
              command = "/usr/bin/togglevt.sh inc";
              event_type = "EV_KEY";
              key_state = "released";
              keys = [
                "KEY_VOLUMEDOWN"
                "KEY_POWER"
              ];
              name = "increment";
            }
            {
              command = "/usr/bin/togglevt.sh start";
              event_type = "EV_KEY";
              key_state = "pressed";
              keys = [
                "KEY_VOLUMEDOWN"
              ];
              name = "start";
            }
          ];
        }
      '';
    };
  };
  config = lib.mkIf cfg.enable {
    environment.etc."hkdm/config.d/ttyescape.toml" = {
      source = settings;
      mode = "0400";
    };
    systemd.services.hkdm = {
      description = hkdm.meta.description;
      wantedBy = [ "default.target" ];
      path = [ pkgs.bash ];
      serviceConfig = {
        ExecStart = "${lib.getExe hkdm} --config /etc/hkdm/config.d ${lib.optionalString cfg.verbose "-v"}";
        Restart = "always";
        RestartSec = "5";
      };
    };
  };
}
