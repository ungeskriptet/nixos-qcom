{
  pkgs,
  inputs,
  ...
}:
let
  selfPkgs = inputs.self.packages.${pkgs.system};
in
{
  imports = [
    ./base.nix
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
    fastfetch
    firefox-mobile
    gnome-console
    selfPkgs.reboot-mode
  ];

  networking = {
    firewall.enable = false;
    networkmanager.enable = true;
  };

  services = {
    xserver.desktopManager.phosh = {
      enable = true;
      user = "user";
      group = "users";
      phocConfig = {
        outputs.DSI-1.scale = 3;
      };
    };
  };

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
