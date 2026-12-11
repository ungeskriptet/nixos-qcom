{
  lib,
  config,
  pkgs,
  inputs,
  ...
}:
let
  cfg = config.services.clampazzo;
in
{
  options.services.clampazzo = {
    enable = lib.mkEnableOption "clampazzo";
    package =
      lib.mkPackageOption inputs.self.packages.${pkgs.stdenv.hostPlatform.system} "clampazzo"
        { };
  };

  config = lib.mkIf cfg.enable {
    systemd = {
      packages = [ cfg.package ];
      user = {
        paths = {
          clampazzo.wantedBy = [ "paths.target" ];
        };
      };
    };
  };
}
