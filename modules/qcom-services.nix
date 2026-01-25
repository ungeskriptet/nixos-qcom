{ pkgs, inputs, ... }:
let
  rmtfs-fixed = pkgs.rmtfs.overrideAttrs (finalAttrs: {
    version = "1.1.1";
    src = pkgs.fetchFromGitHub {
      owner = "linux-msm";
      repo = "rmtfs";
      tag = "v${finalAttrs.version}";
      hash = "sha256-ehd8SbKNOpyVoF9oc7e5uYmJOHI+Q6woLyvwO8hhKEc=";
    };
  });
  tqftpserv-fixed = pkgs.tqftpserv.overrideAttrs {
    version = "1.1-unstable-2025-08-01";
    src = pkgs.fetchFromGitHub {
      owner = "linux-msm";
      repo = "tqftpserv";
      rev = "408ca1ed5e4e0a9ac3650b13d3f3c60079b3e2a3";
      hash = "sha256-IlM/HVdo/7cA9NnJrCW/B0yKks5jWYqxRyy3ay4wDr8=";
    };
  };
in
{
  systemd = {
    packages = with pkgs; [
      rmtfs-fixed
      tqftpserv-fixed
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
}
