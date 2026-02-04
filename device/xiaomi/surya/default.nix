{
  pkgs,
  inputs,
  ...
}:
let
  selfPkgs = inputs.self.packages.${pkgs.stdenv.hostPlatform.system};
in
{
  imports = [
    ./base.nix
    ../../../modules/ttyescape.nix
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
    superTuxKart
    telegram-desktop
  ];

  networking = {
    firewall.enable = false;
    networkmanager = {
      enable = true;
      plugins = with pkgs; [
        networkmanager-vpnc
      ];
    };
  };

  services = {
    avahi = {
      enable = true;
      openFirewall = true;
      publish = {
        enable = true;
        addresses = true;
        workstation = true;
      };
    };
    ttyescape.enable = true;
    xserver.desktopManager.phosh = {
      enable = true;
      user = "user";
      group = "users";
      phocConfig = {
        outputs.DSI-1.scale = 3;
      };
    };
  };

  i18n.inputMethod.enable = false;

  hardware.sensor.iio.enable = true;

  nixpkgs.overlays = [
    (final: super: {
      makeModulesClosure = x: super.makeModulesClosure (x // { allowMissing = true; });
    })
  ];

  nix = {
    settings.experimental-features = [
      "flakes"
      "nix-command"
    ];
  };
}
