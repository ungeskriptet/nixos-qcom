{
  lib,
  config,
  pkgs,
  ...
}:
let
  sshPubkey = [
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIAVyRhYr6ZJdY3wAlHJzC6yHrzW1he8QNmo/OmYhEbaG david-w.eu"
  ];
  firmware = pkgs.callPackage ../../../pkgs/google/sargo/firmware.nix { };
in
{
  imports = [
    ../../../modules/hexagonrpcd.nix
    ../../../modules/qcom-services.nix
    ../../../modules/usb-tethering.nix
    ../../../modules/nixpkgs-config.nix
    ../../../modules/module-list.nix
    ./repart.nix
    ./sdimage.nix
  ];

  boot = {
    consoleLogLevel = 7;
    kernelPackages = pkgs.linuxPackagesFor (pkgs.callPackage ../../../pkgs/qcom/sdm670/linux { });
    loader = {
      grub.enable = false;
      systemd-boot = {
        enable = true;
        installDeviceTree = true;
      };
    };
    kernel = {
      sysctl = {
        "net.ipv4.conf.default.rp_filter" = 0;
        "net.ipv4.conf.all.rp_filter" = 0;
        "vm.max_map_count" = 1048576;
      };
    };
    initrd = {
      extraFirmwarePaths = [
        "qcom/a630_gmu.bin"
        "qcom/a630_sqe.fw"
        "qcom/sdm670/sargo/a615_zap.mbn"
      ];
      kernelModules = [
        "drv2624"
        "ff_memless"
        "gpi"
        "i2c_qcom_geni"
        "lmh"
        "msm"
        "panel_samsung_s6e3fa7"
        "phy_qcom_qusb2"
        "qcom_pon"
        "qcom_refgen_regulator"
        "qcom_spmi_adc5"
        "qcom_spmi_adc_tm5"
        "qcom_spmi_temp_alarm"
        "rmi_core"
        "rmi_i2c"
        "ttynull"
      ];
      supportedFilesystems.ext4 = true;
      systemd.storePaths = [
        (lib.getExe' pkgs.multipath-tools "kpartx")
      ];
      services.udev.rules = ''
        IMPORT{db}="ID_PART_ENTRY_NAME"
        SUBSYSTEM=="block", ENV{ID_PART_ENTRY_NAME}=="userdata", RUN+="${lib.getExe' pkgs.multipath-tools "kpartx"} -afs $devnode"
      '';
    };
    kernelModules = [
      "libcomposite"
    ];
    kernelParams = [
      "systemd.show_status=true"
      "console=tty0"
    ];
  };

  systemd = {
    oomd = {
      enableSystemSlice = true;
      enableRootSlice = true;
    };
    user = {
      slices = {
        app.sliceConfig = {
          ManagedOOMMemoryPressure = "kill";
          ManagedOOMMemoryPressureLimit = "50%";
        };
      };
    };
    services = {
      expand-root-partition = {
        description = "Grow the root partition";
        unitConfig = {
          DefaultDependencies = false;
          ConditionPathExists = "/nix-path-registration";
        };
        wantedBy = [ "sysinit.target" ];
        before = [
          "sysinit.target"
          "shutdown.target"
          "register-nix-paths.service"
        ];
        after = [ "local-fs.target" ];
        conflicts = [ "shutdown.target" ];
        restartIfChanged = false;
        serviceConfig = {
          Type = "oneshot";
          RemainAfterExit = true;
        };
        path = with pkgs; [
          e2fsprogs
          multipath-tools
          systemd
          util-linux
        ];
        script = ''
          echo ",+," | sfdisk -N2 --no-reread /dev/disk/by-partlabel/userdata
          kpartx -u /dev/disk/by-partlabel/userdata
          udevadm settle
          resize2fs /dev/disk/by-label/NIXOS_ROOT
        '';
      };
      register-nix-paths = {
        description = "Register Nix Store Paths";
        unitConfig = {
          DefaultDependencies = false;
          ConditionPathExists = "/nix-path-registration";
        };
        wantedBy = [ "sysinit.target" ];
        before = [
          "sysinit.target"
          "shutdown.target"
          "nix-daemon.socket"
          "nix-daemon.service"
        ];
        after = [ "local-fs.target" ];
        conflicts = [ "shutdown.target" ];
        restartIfChanged = false;
        serviceConfig = {
          Type = "oneshot";
          RemainAfterExit = true;
        };
        script = ''
          ${lib.getExe' config.nix.package.out "nix-store"} --load-db < /nix-path-registration

          # nixos-rebuild also requires a "system" profile and an /etc/NIXOS tag.
          touch /etc/NIXOS
          ${lib.getExe' config.nix.package.out "nix-env"} -p /nix/var/nix/profiles/system --set /run/current-system

          # Prevents this from running on later boots.
          rm -f /nix-path-registration
        '';
      };
      iio-sensor-proxy.serviceConfig = {
        TimeoutStopSec = 3;
      };
    };
  };

  security.pam.services = {
    sshd.rules.session.systemd = {
      settings = {
        inhibit = "sleep";
      };
    };
  };

  environment = {
    systemPackages = with pkgs; [
      vim
      parted
    ];
    sessionVariables = {
      GST_PLUGIN_FEATURE_RANK = lib.concatStringsSep "," [
        "v4l2h264dec:SECONDARY"
        "v4l2h264enc:NONE"
        "v4l2h265dec:SECONDARY"
        "v4l2h265enc:NONE"
        "v4l2mpeg2dec:SECONDARY"
        "v4l2vp8dec:SECONDARY"
        "v4l2vp8enc:NONE"
        "v4l2vp9dec:SECONDARY"
      ];
      QT_QUICK_CONTROLS_MOBILE = "true";
    };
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
    networkmanager = {
      enable = lib.mkDefault true;
      settings = {
        device = {
          "wifi.scan-rand-mac-address" = true;
        };
        connection = {
          "wifi.cloned-mac-address" = "stable";
          "ethernet.cloned-mac-address" = "stable";
        };
      };
    };
  };

  services = {
    journald.settings.Journal = {
      SystemMaxUse = "1G";
    };
    logind.settings.Login = {
      NAutoVTs = 6;
      HandlePowerKey = "ignore";
      HandlePowerKeyLongPress = "poweroff";
    };
    openssh.enable = true;
    hexagonrpcd = {
      enable = true;
      firmwarePackage = firmware.hexagon;
    };
    udev = {
      extraRules = ''
        SUBSYSTEM=="misc", KERNEL=="fastrpc-adsp*", ENV{IIO_SENSOR_PROXY_TYPE}+="ssc-accel ssc-proximity"
        SUBSYSTEM=="misc", KERNEL=="fastrpc-sdsp*", ENV{IIO_SENSOR_PROXY_TYPE}+="ssc-accel ssc-proximity"
        IMPORT{builtin}="path_id", IMPORT{builtin}="blkid"
        ENV{ID_PATH}=="", GOTO="setro_end"
        ENV{ID_PART_ENTRY_NAME}=="", GOTO="setro_end"
        ACTION=="add", SUBSYSTEM=="block", \
          ENV{ID_PATH}=="platform-7c4000.mmc", ENV{ID_PART_ENTRY_NAME}!="userdata", \
          RUN+="${lib.getExe' pkgs.util-linux "blockdev"} --setro $devnode"
        LABEL="setro_end"
      '';
    };
    upower = {
      percentageLow = 10;
      percentageCritical = 5;
      percentageAction = 3;
      criticalPowerAction = "PowerOff";
    };
  };

  programs.git.enable = true;

  security.sudo.wheelNeedsPassword = false;

  hardware = {
    enableRedistributableFirmware = true;
    firmware = [ firmware ];
    deviceTree = {
      enable = true;
      name = "qcom/sdm670-google-sargo.dtb";
    };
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

  nixpkgs = {
    overlays = [
      (final: super: {
        makeModulesClosure = x: super.makeModulesClosure (x // { allowMissing = true; });
      })
    ];
    allowPackages = [ "olm" ];
  };

  nix.settings = {
    experimental-features = [
      "flakes"
      "nix-command"
    ];
    trusted-users = [ "@wheel" ];
  };
  system.stateVersion = "26.11";
}
