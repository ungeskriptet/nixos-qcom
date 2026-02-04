{
  lib,
  config,
  pkgs,
  ...
}:
let
  sshPubkey = [
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIP+HHP+nC6vrDwqEbTgiNhFnaqD3WEBgZMq7FUPWV0Ls david-w.eu"
  ];
  firmware = pkgs.callPackage ../../../pkgs/xiaomi/surya/firmware.nix { };
in
{
  imports = [
    ../../../modules/hexagonrpcd.nix
    ../../../modules/overlays.nix
    ../../../modules/qcom-services.nix
    ../../../modules/usb-tethering.nix
    ./repart.nix
    ./sdimage.nix
  ];

  boot = {
    consoleLogLevel = 7;
    kernelPackages = pkgs.linuxPackagesFor (pkgs.callPackage ../../../pkgs/linux-sm7150.nix { });
    loader = {
      grub.enable = false;
      systemd-boot = {
        enable = true;
        installDeviceTree = true;
        extraPreInstallCommands = ''
          export PATH="${
            lib.makeBinPath [
              pkgs.systemd
              pkgs.coreutils
            ]
          }:$PATH"
          export SYSTEMD_RELAX_ESP_CHECKS=1
          if [ -f /boot/EFI/Linux/nixos.efi ]; then
            rm -rf /boot/*
            bootctl --esp-path=/boot install
          fi
        '';
      };
    };
    initrd = {
      systemd =
        let
          grep = lib.getExe' pkgs.gnugrep "grep";
          kpartx = lib.getExe' pkgs.multipath-tools "kpartx";
          parted = lib.getExe' pkgs.parted "parted";
        in
        {
          enable = true;
          emergencyAccess = true;
          root = "gpt-auto";
          storePaths = [
            grep
            kpartx
            parted
          ];
          services.initrd-subpartitions = {
            description = "Mount subpartitions";
            requiredBy = [ "initrd.target" ];
            before = [
              "sysroot.mount"
              "initrd-find-nixos-closure.service"
            ];
            serviceConfig = {
              Type = "oneshot";
              RemainAfterExit = true;
            };
            script = ''
              ${parted} -s /dev/sda16 print free | \
                tail -n2 | \
                head -n1 | \
                ${grep} -qi "free space" && ${parted} -f -s /dev/sda16 resizepart 2 100%
              ${kpartx} -afs /dev/sda16
            '';
          };
        };
      supportedFilesystems.ext4 = true;
    };
    kernelModules = [
      "libcomposite"
    ];
    kernelParams = [
      "systemd.show_status=true"
      "console=tty0"
    ];
    postBootCommands = ''
      # On the first boot do some maintenance tasks
      if [ -f /nix-path-registration ]; then
        set -euo pipefail
        set -x

        ${pkgs.e2fsprogs}/bin/resize2fs /dev/disk/by-label/NIXOS_ROOT

        # Register the contents of the initial Nix store
        ${config.nix.package.out}/bin/nix-store --load-db < /nix-path-registration

        # nixos-rebuild also requires a "system" profile and an /etc/NIXOS tag.
        touch /etc/NIXOS
        ${config.nix.package.out}/bin/nix-env -p /nix/var/nix/profiles/system --set /run/current-system

        # Prevents this from running on later boots.
        rm -f /nix-path-registration
      fi
    '';
  };

  users = {
    mutableUsers = false;
    users = {
      user = {
        isNormalUser = true;
        description = "User";
        extraGroups = [
          "wheel"
        ]
        ++ lib.optionals config.networking.networkmanager.enable [ "networkmanager" ];
        password = "147147";
        openssh.authorizedKeys.keys = sshPubkey;
      };
      root = {
        openssh.authorizedKeys.keys = sshPubkey;
      };
    };
  };

  networking = {
    useNetworkd = lib.mkDefault true;
    useDHCP = lib.mkDefault false;
    firewall.enable = lib.mkDefault false;
    networkmanager.enable = lib.mkDefault true;
  };

  services = {
    logind.settings.Login = {
      HandlePowerKey = "ignore";
      HandlePowerKeyLongPress = "poweroff";
    };
    openssh.enable = true;
    hexagonrpcd.firmwareDir = "${firmware}/usr/share/qcom/sm7150/Xiaomi/surya";
  };

  programs.git.enable = true;

  security.sudo.wheelNeedsPassword = false;

  hardware = {
    enableRedistributableFirmware = true;
    firmware = [ firmware ];
    deviceTree.enable = true;
  };

  fileSystems = {
    "/" = {
      device = "/dev/disk/by-label/NIXOS_ROOT";
      fsType = "ext4";
    };
    "/boot" = {
      device = "/dev/disk/by-label/ESP";
      fsType = "vfat";
      options = [
        "fmask=0077"
        "dmask=0077"
      ];
    };
  };

  nixpkgs.overlays = [
    (final: super: {
      makeModulesClosure = x: super.makeModulesClosure (x // { allowMissing = true; });
    })
  ];

  nix.settings = {
    experimental-features = [
      "flakes"
      "nix-command"
    ];
    trusted-users = [ "@wheel" ];
  };
  system.stateVersion = "25.11";
}
