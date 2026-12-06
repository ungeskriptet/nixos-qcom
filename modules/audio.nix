{
  lib,
  config,
  ...
}:
let
  cfg = config.hardware.alsa.ucm;
  ucmConf = "${cfg.package}/share/alsa/ucm2";
in
{
  options.hardware.alsa.ucm.package = lib.mkOption {
    description = ''
      A package providing ALSA UCM2 configs.
    '';
    type = lib.types.nullOr lib.types.package;
    default = null;
  };
  config = lib.mkIf (cfg.package != null) {
    environment.variables.ALSA_CONFIG_UCM2 = ucmConf;

    systemd.user.services = {
      pipewire.environment.ALSA_CONFIG_UCM2 = ucmConf;
      wireplumber.environment.ALSA_CONFIG_UCM2 = ucmConf;
    };

    security.rtkit.enable = true;

    services = {
      pulseaudio.enable = false;
      pipewire = {
        enable = true;
        alsa.enable = true;
        pulse.enable = true;
        wireplumber = {
          enable = true;
          extraConfig = {
            "51-qcom" = {
              "monitor.alsa.rules" = [
                {
                  matches = [
                    { "node.name" = "~alsa_input.*"; }
                    { "node.name" = "~alsa_output.*"; }
                  ];
                  actions = {
                    update-props = {
                      "audio.format" = "S16LE";
                      "audio.rate" = 48000;
                      "api.alsa.period-size" = 4096;
                      "api.alsa.period-num" = 6;
                      "api.alsa.headroom" = 512;
                    };
                  };
                }
              ];
            };
          };
        };
      };
    };
  };
}
