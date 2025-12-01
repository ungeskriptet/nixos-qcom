{ pkgs, ... }:
{
  systemd = {
    packages = with pkgs; [
      rmtfs
      tqftpserv
    ];

    services = {
      rmtfs.wantedBy = [ "multi-user.target" ];
      tqftpserv.wantedBy = [ "multi-user.target" ];
    };
  };
}
