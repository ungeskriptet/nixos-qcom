{
  lib,
  pkgs,
  config,
  inputs,
  ...
}:
let
  cfg = config.services.hexagonrpcd;
in
{
  options.services.hexagonrpcd = {
    enable = lib.mkEnableOption "hexagonrpcd";
    package =
      lib.mkPackageOption inputs.self.packages.${pkgs.stdenv.hostPlatform.system} "hexagonrpc"
        { };
    firmwarePackage = lib.mkOption {
      description = ''
        The firmware package to use.
      '';
      type = lib.types.nullOr lib.types.package;
      default = null;
    };
  };
  config = lib.mkIf cfg.enable {
    assertions = [
      {
        assertion = cfg.firmwarePackage != null;
        message = "services.hexagonrpcd.firmwarePackage must be set";
      }
    ];
    users = {
      groups.fastrpc = { };
      users.fastrpc = {
        isSystemUser = true;
        group = "fastrpc";
      };
    };

    environment = {
      systemPackages = [ cfg.firmwarePackage ];
    };

    services.udev.extraRules = ''
      ACTION=="remove", GOTO="fastrpc_end"
      SUBSYSTEM=="misc", KERNEL=="fastrpc-adsp*", ENV{IIO_SENSOR_PROXY_TYPE}+="ssc-accel ssc-proximity"
      SUBSYSTEM=="misc", KERNEL=="fastrpc-sdsp*", ENV{IIO_SENSOR_PROXY_TYPE}+="ssc-accel ssc-proximity"
      SUBSYSTEM=="misc", KERNEL=="fastrpc-*", OWNER="fastrpc", GROUP="fastrpc", MODE="600", TAG+="systemd"
      SUBSYSTEM=="misc", KERNEL=="fastrpc-adsp-secure", SYMLINK="fastrpc-adsp"
      LABEL="fastrpc_end"
    '';

    systemd = {
      packages = [ cfg.package ];
      services = {
        hexagonrpcd-adsp-rootpd.wantedBy = [ "multi-user.target" ];
        hexagonrpcd-adsp-sensorspd.wantedBy = [ "multi-user.target" ];
        hexagonrpcd-sdsp.wantedBy = [ "multi-user.target" ];
      };
    };
  };
}
