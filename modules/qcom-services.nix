{
  pkgs,
  config,
  inputs,
  ...
}:
{
  imports = [
    ./q6voiced.nix
    ./qcom-modem-gnss.nix
  ];

  systemd = {
    packages = with pkgs; [
      rmtfs
      tqftpserv
      inputs.self.packages.${pkgs.stdenv.hostPlatform.system}.swclock-offset
      inputs.self.packages.${pkgs.stdenv.hostPlatform.system}.msm-modem
      _81voltd
    ];

    services = {
      rmtfs-dir = {
        unitConfig = {
          # https://github.com/linux-msm/rmtfs/pull/39
          ConditionFirmware = [
            "!device-tree-compatible(qcom,sdm670)"
            "!device-tree-compatible(qcom,sdm845)"
          ];
        };
      };
      rmtfs.wantedBy = [ "multi-user.target" ];
      tqftpserv.wantedBy = [ "multi-user.target" ];
      "81voltd" = {
        wantedBy = [ "multi-user.target" ];
        # TODO: Upstream has After=ModemManager.target, is that correct?
        after = [ config.systemd.services.ModemManager.name ];
      };
      msm-modem-uim-selection.wantedBy = [ "multi-user.target" ];
    };

    targets = {
      swclock-offset.wantedBy = [ "multi-user.target" ];
    };
  };

  services = {
    qcom-modem-gnss.enable = true;
    bootmac.enable = true;
  };
}
