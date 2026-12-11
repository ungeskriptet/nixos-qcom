{
  lib,
  pkgs,
  config,
  ...
}:
let
  cfg = config.services.qcom-modem-gnss;
in
{
  options.services.qcom-modem-gnss = {
    enable = lib.mkEnableOption "Qualcomm GNSS Modem Setup";
  };

  config = lib.mkIf cfg.enable {
    systemd = {
      services = {
        qcom-modem-gnss = {
          description = "Qualcomm GNSS Modem Setup";
          after = [ config.systemd.services.ModemManager.name ];
          wants = [ config.systemd.services.ModemManager.name ];
          wantedBy = [ "multi-user.target" ];
          startLimitIntervalSec = 300;
          startLimitBurst = 10;
          serviceConfig = {
            Type = "oneshot";
            ExecStart = [
              "${lib.getExe' pkgs.libqmi "qmicli"} -d qrtr://0 --loc-set-engine-lock=mt"
              "${lib.getExe' pkgs.libqmi "qmicli"} -d qrtr://0 --loc-set-nmea-types=all"
            ];
            Restart = "on-failure";
            RestartSec = 30;
          };
        };
      };
    };
  };
}
