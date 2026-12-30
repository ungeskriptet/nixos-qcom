{ libqmi, fetchFromGitLab }:
libqmi.overrideAttrs (prev: {
  version = "1.39.1-unstable-2026-11-15";

  src = fetchFromGitLab {
    domain = "gitlab.freedesktop.org";
    owner = "mobile-broadband";
    repo = "libqmi";
    rev = "1cad48593c8335b9b18992f97bf5320b110a112a";
    hash = "sha256-sa4+h6JrjLn4BsOaQ5FHeTAxx9eWjvdwPLx0Ly3o8fc=";
  };
})
