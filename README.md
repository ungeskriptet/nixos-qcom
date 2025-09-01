# nixos-sm7150
Build on x86_64-linux host:
```
$ nix build git+https://codeberg.org/ungeskriptet/nixos-sm7150#nixosConfigurations.sm7150-cross.config.system.build.image
```

Build on aarch64-linux host:
```
$ nix build git+https://codeberg.org/ungeskriptet/nixos-sm7150#nixosConfigurations.sm7150.config.system.build.image
```