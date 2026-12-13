{
  lib,
  pkgs,
  config,
  ...
}:
let
  cfg = config.services.mmglru;
in
{
  options.services.mmglru = {
    enable = lib.mkEnableOption "multi-gen LRU thrashing prevention";
  };
  config = lib.mkIf cfg.enable {
    systemd = {
      services = {
        mmglru = {
          description = "Configure multi-gen LRU thrashing prevention";
          documentation = [ "https://www.kernel.org/doc/html/next/admin-guide/mm/multigen_lru.html" ];
          wantedBy = [ "basic.target" ];
          unitConfig = {
            ConditionPathExists = "/sys/kernel/mm/lru_gen/min_ttl_ms";
          };
          serviceConfig = {
            Type = "oneshot";
            RemainAfterExit = true;
            ExecStart = "${lib.getExe pkgs.bash} -c 'echo 500 > /sys/kernel/mm/lru_gen/min_ttl_ms'";
            ExecStop = "${lib.getExe pkgs.bash} -c 'echo 0 > /sys/kernel/mm/lru_gen/min_ttl_ms'";
          };
        };
      };
    };
  };
}
