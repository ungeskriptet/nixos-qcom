{
  lib,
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
    calls.enable = true;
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
    firefox = {
      enable = true;
      package = pkgs.firefox-mobile;
      # Use policies from mobile-config-firefox
      policies = lib.mkForce { };
      nativeMessagingHosts.packages = [ pkgs.firefoxpwa ];
    };
  };

  environment.systemPackages = with pkgs; [
    snapshot
    passes
    alsa-utils
    fastfetch
    fractal
    gnome-console
    gnome-maps
    gnome-text-editor
    gnome-usage
    loupe
    nautilus
    papers
    phosh-mobile-settings
    ripgrep
    showtime
    stevia
    supertuxkart
    bazaar
    chatty
    gnome-calculator
    gapless
    diebahn
    pipeline
    gnome-clocks
    gnome-calendar
    gnome-contacts
    convey
    tuba
    cameractrl
    phosh-osk-data.de
    phosh-osk-data.en
    phosh-osk-data.pl
    hunspellDicts.de-de
    hunspellDicts.en-us
    hunspellDicts.pl-pl
    dconf-editor
    phosh-wifi-qr-connect
    phosh-antispam
    bustle
    d-spy
    phosh-file-selector
    immich-cli
    firefoxpwa
    inputs.self.packages.${pkgs.stdenv.hostPlatform.system}.bitwardenpwa
  ];

  boot = {
    plymouth = {
      enable = true;
      extraConfig = ''
        DeviceScale=3
        # Let power button act like escape
        XkbExtraEscButton=0x1008ff2a
      '';
    };
  };

  services = {
    flatpak.enable = true;
    tailscale.enable = true;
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
    displayManager.phrog = {
      enable = true;
      osk.package = pkgs.stevia;
      phocConfig = {
        "output:DSI-1" = {
          scale = 3;
        };
      };
    };
    q6voiced = {
      enable = true;
      config = {
        q6voice_card = "0";
        q6voice_device = "4";
      };
    };
    clampazzo.enable = true;
    zram-generator = {
      enable = true;
      settings = {
        zram0 = { };
      };
    };
    geoclue2 = {
      enable = true;
      whitelistedAgents = [
        "sm.puri.Phosh"
      ];
    };
    cellbroadcastd.enable = true;
  };

  systemd = {
    services = {
      phosh.enable = false;
    };
    user = {
      services = {
        xdg-user-dirs.wantedBy = [ "graphical-session-pre.target" ];
      };
    };
  };

  networking = {
    modemmanager = {
      package = inputs.self.packages.${pkgs.stdenv.hostPlatform.system}.modemmanager;
    };
  };

  hardware = {
    sensor.iio = {
      enable = true;
      package = inputs.self.packages.${pkgs.stdenv.hostPlatform.system}.iio-sensor-proxy;
    };
    alsa.ucm.package = inputs.self.packages.${pkgs.stdenv.hostPlatform.system}.alsa-ucm-conf-sdm670;
  };
}
