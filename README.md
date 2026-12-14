# nixos-qcom
> Note: It's recommended to build on an aarch64-linux host since most cross-compiled packages aren't available in any binary caches and building with QEMU is quite slow.

Use this command to run the flasher:
```
# Build on aarch64-linux natively:
$ nix run -L .#nixosConfigurations.google-sargo-minimal.config.nixos-qcom.flasher

# Cross-compile from x86_64-linux to aarch64-linux:
$ nix run -L .#nixosConfigurations.google-sargo-minimal-cross.config.nixos-qcom.flasher
```

#### Supported devices:
- `google-sargo`: Google Pixel 3a

## See also
- [nixos-qcm6490](https://github.com/matthewcroughan/nixos-qcm6490), which this repo is partially based on
- The [postmarketOS wiki](https://wiki.postmarketos.org/wiki/Main_Page) for your device
