{ pkgs, inputs, ... }:
let
  selfPkgs = inputs.self.packages.${pkgs.system};
in
{
  systemd = {
    packages = [
      selfPkgs.qrtr
      selfPkgs.rmtfs
      selfPkgs.tqftpserv
    ];

    services = {
      rmtfs.wantedBy = [ "multi-user.target" ];
      tqftpserv.wantedBy = [ "multi-user.target" ];
    };
  };
}
