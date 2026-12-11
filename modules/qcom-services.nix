{ pkgs, inputs, ... }:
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
    ];

    services = {
      rmtfs.wantedBy = [ "multi-user.target" ];
      tqftpserv.wantedBy = [ "multi-user.target" ];
    };

    targets = {
      swclock-offset.wantedBy = [ "multi-user.target" ];
    };
  };

  services = {
    qcom-modem-gnss.enable = true;
  };
}
