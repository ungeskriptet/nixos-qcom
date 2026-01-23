{ ... }:
{
  nixpkgs.overlays = [
    (self: super: {
      python3 = (
        super.python3.override {
          packageOverrides = final: prev: {
            setuptools-rust = prev.setuptools-rust.overrideAttrs (oldAttrs: {
              setupHooks =
                if prev.python.pythonOnTargetForTarget == { } then
                  null
                else
                  super.replaceVars oldAttrs.setupHook.src {
                    pyLibDir =
                      if (oldAttrs.setupHook.stdenv.hostPlatform == oldAttrs.setupHook.stdenv.targetPlatform) then
                        "${prev.python}/lib/${prev.python.libPrefix}"
                      else
                        "${prev.python.pythonOnTargetForTarget}/lib/${prev.python.pythonOnTargetForTarget.libPrefix}";
                    cargoBuildTarget = oldAttrs.setupHook.stdenv.targetPlatform.rust.rustcTargetSpec;
                    cargoLinkerVar = oldAttrs.setupHook.stdenv.targetPlatform.rust.cargoEnvVarTarget;
                    targetLinker = "${super.stdenv.cc}/bin/${super.stdenv.cc.targetPrefix}cc";
                  };
            });
          };
        }
      );
      python3Packages = self.python3.pkgs.overrideScope (
        final: prev: {
          anyio = prev.anyio.overrideAttrs (oldAttrs: {
            disabledTests = prev.disabledTests ++ [ "test_run_in_custom_limiter" ];
          });
        }
      );
    })
  ];
}
