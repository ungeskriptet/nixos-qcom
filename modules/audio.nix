{
  config,
  pkgs,
  inputs,
  ...
}:
let
  alsa-ucm-conf-sm7150 = pkgs.callPackage ../pkgs/alsa-ucm-conf-sm7150.nix { };
in
{
  environment.variables.ALSA_CONFIG_UCM2 = "${alsa-ucm-conf-sm7150}/share/alsa/ucm2";

  systemd.user.services = {
    pipewire.environment.ALSA_CONFIG_UCM2 = config.environment.variables.ALSA_CONFIG_UCM2;
    wireplumber.environment.ALSA_CONFIG_UCM2 = config.environment.variables.ALSA_CONFIG_UCM2;
  };

  security.rtkit.enable = true;

  services = {
    pulseaudio.enable = false;
    pipewire = {
      enable = true;
      alsa.enable = true;
      pulse.enable = true;
      wireplumber.enable = true;
    };
  };
}
