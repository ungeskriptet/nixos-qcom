// Bitwarden PWA
const { classes: Cc, interfaces: Ci, utils: Cu } = Components;
const { FileUtils } = ChromeUtils.importESModule(
        "resource://gre/modules/FileUtils.sys.mjs",
);

try {
        const chromeManifest = new FileUtils.File(
                "@bitwardenPwaPath@/chrome.manifest",
        );
        Components.manager
                .QueryInterface(Ci.nsIComponentRegistrar)
                .autoRegister(chromeManifest);
        ChromeUtils.importESModule("chrome://bitwardenpwa/content/boot.sys.mjs");
} catch (e) {
        Cu.reportError(`Bitwarden PWA: ${e}`);
}
