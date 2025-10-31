# nixos-qcom
> Note: It's recommended to build on an aarch64-linux host since the cross-compiled packages aren't available in any binary caches and building with QEMU is quite slow.

Use this command to build on an aarch64-linux or x86_64-linux host:
```
$ nix build git+https://codeberg.org/ungeskriptet/nixos-qcom#<device name>
```

#### Supported devices:
- `xiaomi-surya-huaxing`: Xiaomi POCO X3 NFC (Huaxing Panel)
- `xiaomi-surya-tianma`: Xiaomi POCO X3 NFC (Tianma Panel)

## See also
- [nixos-qcm6490](https://github.com/matthewcroughan/nixos-qcm6490), which this repo is partially based on
- The [postmarketOS wiki](https://wiki.postmarketos.org/wiki/Main_Page) for your device
