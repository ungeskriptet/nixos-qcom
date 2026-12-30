{ pkgs, inputs, ... }:
{
  nixpkgs.overlays = [
    (final: prev: {
      modemmanager = inputs.self.packages.${pkgs.stdenv.hostPlatform.system}.modemmanager;
      libqmi = inputs.self.packages.${pkgs.stdenv.hostPlatform.system}.libqmi;
    })
  ];
}
