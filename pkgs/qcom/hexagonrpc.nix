{
  lib,
  hexagonrpc,
  fetchFromGitHub,
}:
hexagonrpc.overrideAttrs {
  src = fetchFromGitHub {
    owner = "ungeskriptet";
    repo = "hexagonrpc";
    rev = "ea59007847d24397eea1d78ee22da6c808a70a35";
    hash = "sha256-uQEEVx+gYc1oHEoyvWHmwzQ5fz/d/molY9aeck0QhTE=";
  };

  mesonFlags = [
    (lib.mesonOption "hexagonrpcd_root_dir" "/run/current-system/sw/share/qcom")
  ];
}
