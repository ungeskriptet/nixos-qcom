{ lib, pkgs, ... }:
{
  fileSystems."/sys/kernel/config" = {
    device = "none";
    fsType = "configfs";
  };

  systemd.services.usb-tethering = {
    description = "USB Tethering";
    wantedBy = [ "multi-user.target" ];
    environment = {
      deviceinfo_manufacturer = "NixOS";
      deviceinfo_name = "NixOS Qualcomm";
      deviceinfo_usb_idProduct = "0xEFE8";
      deviceinfo_usb_idVendor = "0x1F3A";
      deviceinfo_usb_serialnumber = "NixOS";
    };
    script = ''
      echo_kmsg() {
        echo ----------------------------------------------------------------------- | tee /dev/kmsg
        echo $@ | tee /dev/kmsg
        echo ----------------------------------------------------------------------- | tee /dev/kmsg
      }
      echo_kmsg "Setting up USB tethering"
      setup_usb_network_configfs() {
        CONFIGFS=/sys/kernel/config/usb_gadget/

        if ! [ -e "$CONFIGFS" ]; then
          echo_kmsg "  $CONFIGFS does not exist, skipping configfs usb gadget"
          return
        else
          echo_kmsg "$CONFIGFS is here"
        fi

        usb_idVendor="''${deviceinfo_usb_idVendor:-0x18D1}"   # default: Google Inc.
        usb_idProduct="''${deviceinfo_usb_idProduct:-0xD001}" # default: Nexus 4 (fastboot)
        usb_serialnumber="''${deviceinfo_usb_serialnumber:-postmarketOS}"
        usb_rndis_function="''${deviceinfo_usb_rndis_function:-ncm.usb0}"

        echo_kmsg "  Setting up an USB gadget through configfs"
        mkdir $CONFIGFS/g1 || echo_kmsg "  Couldn't create $CONFIGFS/g1"
        echo "$usb_idVendor"  > "$CONFIGFS/g1/idVendor"
        echo "$usb_idProduct" > "$CONFIGFS/g1/idProduct"

        mkdir $CONFIGFS/g1/strings/0x409 || echo_kmsg "  Couldn't create $CONFIGFS/g1/strings/0x409"

        echo "$deviceinfo_manufacturer" > "$CONFIGFS/g1/strings/0x409/manufacturer"
        echo "$usb_serialnumber"        > "$CONFIGFS/g1/strings/0x409/serialnumber"
        echo "$deviceinfo_name"         > "$CONFIGFS/g1/strings/0x409/product"

        mkdir $CONFIGFS/g1/functions/"$usb_rndis_function" \
                || echo_kmsg "  Couldn't create $CONFIGFS/g1/functions/$usb_rndis_function"
        if [ -f $CONFIGFS/g1/functions/"$usb_rndis_function"/class ]; then
                echo EF > $CONFIGFS/g1/functions/"$usb_rndis_function"/class
                echo 04 > $CONFIGFS/g1/functions/"$usb_rndis_function"/subclass
                echo 01 > $CONFIGFS/g1/functions/"$usb_rndis_function"/protocol
        fi || echo_kmsg "$CONFIGFS/g1/functions/$usb_rndis_function/class not found"

        mkdir $CONFIGFS/g1/configs/c.1 \
                || echo_kmsg "  Couldn't create $CONFIGFS/g1/configs/c.1"
        mkdir $CONFIGFS/g1/configs/c.1/strings/0x409 \
                || echo_kmsg "  Couldn't create $CONFIGFS/g1/configs/c.1/strings/0x409"
        echo "rndis" > $CONFIGFS/g1/configs/c.1/strings/0x409/configuration \
                || echo_kmsg "  Couldn't write configration name"

        ln -s $CONFIGFS/g1/functions/"$usb_rndis_function" $CONFIGFS/g1/configs/c.1 \
                || echo_kmsg "  Couldn't symlink $usb_rndis_function"

        if [ -z "$(ls /sys/class/udc)" ]; then
                echo_kmsg "  No USB Device Controller available"
                return
        fi

        if [ "$(wc -w <$CONFIGFS/g1/UDC)" -gt 0 ]; then
                echo "" > "$CONFIGFS"/g1/UDC || echo_kmsg "  Couldn't write to clear UDC"
        fi
        echo "$(ls /sys/class/udc | head -1)" > "$CONFIGFS"/g1/UDC || echo_kmsg "  Couldn't write new UDC"
        echo_kmsg "$(ls /sys/class/udc | head -1)"
      }

      setup_usb_network_configfs
      ${lib.getExe' pkgs.iproute2 "ip"} address add 172.16.42.1/24 dev usb0
      ${lib.getExe' pkgs.iproute2 "ip"} link set usb0 up
    '';
  };
}
