{
  lib,
  pkgs,
  config,
  inputs,
  ...
}:
let
  cfg = config.services.bootmac;
in
{
  options.services.bootmac = {
    enable = lib.mkEnableOption "bootmac";
    package = lib.mkPackageOption inputs.self.packages.${pkgs.stdenv.hostPlatform.system} "bootmac" { };
  };
  config = lib.mkIf cfg.enable {
    services.udev.packages = [ cfg.package ];
    systemd.packages = [ cfg.package ];
  };
}
