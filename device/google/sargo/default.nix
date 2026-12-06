{
  pkgs,
  inputs,
  ...
}:
{
  imports = [
    ./base.nix
    ../../../modules/ttyescape.nix
    ../../../modules/audio.nix
  ];

  programs = {
    git.enable = true;
    htop.enable = true;
    neovim = {
      enable = true;
      defaultEditor = true;
      viAlias = true;
      vimAlias = true;
    };
    tmux = {
      enable = true;
      extraConfig = ''
        set -g mouse on
      '';
    };
  };

  environment.systemPackages = with pkgs; [
    alsa-utils
    bitwarden-desktop
    epiphany
    fastfetch
    firefox-mobile
    flare-signal
    fractal
    gnome-console
    gnome-maps
    gnome-text-editor
    loupe
    nautilus
    papers
    phosh-mobile-settings
    polari
    ripgrep
    showtime
    stevia
    supertuxkart
    telegram-desktop
  ];

  services = {
    avahi = {
      enable = true;
      nssmdns4 = true;
      nssmdns6 = true;
      openFirewall = true;
      settings = {
        publish = {
          publish-addresses = true;
          disable-publishing = false;
        };
      };
    };
    ttyescape.enable = true;
    desktopManager.phosh = {
      enable = true;
      user = "user";
      group = "users";
      phocConfig = {
        outputs.DSI-1.scale = 3;
      };
    };
    q6voiced = {
      enable = true;
      config = {
        q6voice_card = "0";
        q6voice_device = "4";
      };
    };
  };

  i18n.inputMethod.enable = false;

  hardware = {
    sensor.iio.enable = true;
    alsa.ucm.package = inputs.self.packages.${pkgs.stdenv.hostPlatform.system}.alsa-ucm-conf-sdm670;
  };
}
