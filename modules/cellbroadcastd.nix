{
  lib,
  pkgs,
  config,
  ...
}:
let
  cfg = config.services.cellbroadcastd;
in
{
  options.services.cellbroadcastd = {
    enable = lib.mkEnableOption "cellbroadcastd";
    package = lib.mkPackageOption pkgs "cellbroadcastd" { };
  };

  config = lib.mkIf cfg.enable {
    services.dbus.packages = [ cfg.package ];
    systemd = {
      packages = [ cfg.package ];
      user = {
        services = {
          cellbroadcastd = {
            wantedBy = [ "default.target" ];
          };
        };
      };
    };
  };
}
