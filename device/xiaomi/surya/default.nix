{
  pkgs,
  lib,
  config,
  modulesPath,
  inputs,
  ...
}:
let
  firmware = pkgs.callPackage ../../../pkgs/xiaomi/surya/firmware.nix { };
  selfPkgs = inputs.self.packages.${pkgs.system};
in
{
  imports = [
    "${modulesPath}/image/repart.nix"
    ../../../modules/hexagonrpcd.nix
    ../../../modules/qcom-services.nix
    ../../../modules/usb-tethering.nix
  ];

  # FIXME: Get systemd-boot installed without
  # settings this variable globally
  environment.variables = {
    SYSTEMD_RELAX_ESP_CHECKS = "1";
  };

  boot = {
    consoleLogLevel = 7;
    kernelPackages = pkgs.linuxPackagesFor (pkgs.callPackage ../../../pkgs/linux-sm7150.nix { });
    loader = {
      grub.enable = false;
      systemd-boot = {
        enable = true;
        installDeviceTree = true;
      };
    };
    initrd.systemd.enable = true;
    initrd.systemd.root = "gpt-auto";
    initrd.supportedFilesystems.ext4 = true;
    kernelParams = [
      "systemd.show_status=true"
      "console=tty0"
    ];
  };

  fileSystems = {
    "/" = {
      device = "/dev/disk/by-label/nixos";
      fsType = "ext4";
    };
    "/boot" = {
      device = "/dev/disk/by-label/ESP";
      fsType = "vfat";
    };
  };

  hardware = {
    deviceTree.enable = true;
    deviceTree.name = "qcom/sm7150-xiaomi-surya-huaxing.dtb";
    sensor.iio.enable = true;
    firmware = [ firmware ];
  };

  image.repart = {
    name = "image";
    sectorSize = 4096;
    split = true;
    partitions = {
      "esp" = {
        contents = {
          "/EFI/BOOT/BOOT${pkgs.stdenv.hostPlatform.efiArch}.EFI".source =
            "${pkgs.systemd}/lib/systemd/boot/efi/systemd-boot${pkgs.stdenv.hostPlatform.efiArch}.efi";
          "/EFI/Linux/${config.system.boot.loader.ukiFile}".source =
            "${config.system.build.uki}/${config.system.boot.loader.ukiFile}";
          "/loader/loader.conf".source = pkgs.writeText "loader.conf" ''
            console-mode keep
            default nixos-*
            editor true
            timeout 5
          '';
        };
        repartConfig = {
          Type = "esp";
          Format = "vfat";
          Label = "ESP";
          GrowFileSystem = true;
          SplitName = "boot";
          SizeMaxBytes = "256M";
          SizeMinBytes = "256M";
        };
      };
      "root" = {
        storePaths = [ config.system.build.toplevel ];
        repartConfig = {
          Type = "root";
          Format = "ext4";
          Label = "nixos";
          GrowFileSystem = true;
          Minimize = "guess";
          SplitName = "root";
        };
      };
    };
  };

  hardware.enableRedistributableFirmware = true;

  system.stateVersion = "25.11";

  users = {
    mutableUsers = false;
    users.david = {
      isNormalUser = true;
      description = "David";
      extraGroups = [
        "wheel"
      ]
      ++ lib.optionals config.networking.networkmanager.enable [ "networkmanager" ]
      ++ lib.optionals config.programs.wireshark.enable [ "wireshark" ]
      ++ lib.optionals config.virtualisation.libvirtd.enable [ "libvirt" ]
      ++ lib.optionals config.virtualisation.podman.enable [ "podman" ];
      password = "147147";
      openssh.authorizedKeys.keys = [
        "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIP+HHP+nC6vrDwqEbTgiNhFnaqD3WEBgZMq7FUPWV0Ls david-w.eu"
      ];
    };
    users.root = {
      openssh.authorizedKeys.keys = [
        "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIP+HHP+nC6vrDwqEbTgiNhFnaqD3WEBgZMq7FUPWV0Ls david-w.eu"
      ];
    };
  };

  networking = {
    firewall.enable = false;
    networkmanager.enable = true;
  };

  services = {
    openssh.enable = true;
    hexagonrpcd.firmwareDir = "${firmware}/usr/share/qcom/sm7150/Xiaomi/surya";
    xserver.desktopManager.phosh = {
      enable = true;
      user = "david";
      group = "users";
      phocConfig = {
        outputs.DSI-1.scale = 3;
      };
    };
  };

  security.sudo.wheelNeedsPassword = false;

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
