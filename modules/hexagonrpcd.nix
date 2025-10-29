{
  lib,
  config,
  pkgs,
  inputs,
  ...
}:
let
  cfg = config.services.hexagonrpcd;
  hexagonrpcd = lib.getExe inputs.self.packages.${pkgs.system}.hexagonrpcd;
  description = "Daemon to support Qualcomm Hexagon";
in
{
  options.services.hexagonrpcd.firmwareDir = lib.mkOption {
    type = lib.types.path;
    description = "Path to a directory containing firmware files";
  };
  config = {
    users = {
      groups.fastrpc = { };
      users.fastrpc = {
        isSystemUser = true;
        group = "fastrpc";
      };
    };

    services.udev.extraRules = ''
      SUBSYSTEM=="misc", KERNEL=="fastrpc-*", OWNER="fastrpc", GROUP="fastrpc", MODE="600", TAG+="systemd"
    '';

    systemd.services.hexagonrpcd-adsp-rootpd = {
      description = "${description} ADSP virtual filesystem for RootPD";
      wantedBy = [ "multi-user.target" ];
      unitConfig.ConditionPathExists = [
        "!/dev/fastrpc-sdsp"
        "/dev/fastrpc-adsp"
      ];
      serviceConfig = {
        ExecStart = "${hexagonrpcd} -f /dev/fastrpc-adsp -d adsp -R ${cfg.firmwareDir}";
        Restart = "always";
        RestartSec = "3";
        User = "fastrpc";
        Group = "fastrpc";
      };
    };

    systemd.services.hexagonrpcd-adsp-sensorspd = {
      description = "${description} ADSP virtual filesystem for SensorPD";
      conflicts = [ "suspend.target" ];
      before = [ "suspend.target" ];
      wantedBy = [ "multi-user.target" ];
      unitConfig.ConditionPathExists = [
        "!/dev/fastrpc-sdsp"
        "/dev/fastrpc-adsp"
      ];
      serviceConfig = {
        ExecStart = "${hexagonrpcd} -f /dev/fastrpc-adsp -d adsp -s -R ${cfg.firmwareDir}";
        Restart = "always";
        RestartSec = "3";
        User = "fastrpc";
        Group = "fastrpc";
      };
    };

    systemd.services.hexagonrpcd-sdsp = {
      description = "Daemon to support Qualcomm Hexagon SDSP virtual filesystem";
      conflicts = [ "suspend.target" ];
      before = [ "suspend.target" ];
      wantedBy = [ "multi-user.target" ];
      unitConfig.ConditionPathExists = [ "/dev/fastrpc-sdsp" ];
      serviceConfig = {
        ExecStart = "${hexagonrpcd} -f /dev/fastrpc-sdsp -d sdsp -s -R ${cfg.firmwareDir}";
        Restart = "always";
        RestartSec = "3";
        User = "fastrpc";
        Group = "fastrpc";
      };
    };
  };
}
