const lazy = {};
ChromeUtils.defineLazyGetter(lazy, "log", () => {
	const { ConsoleAPI } = ChromeUtils.importESModule(
		"resource://gre/modules/Console.sys.mjs",
	);

	return new ConsoleAPI({
		prefix: "DAVID",
		maxLogLevel: "warn",
		maxLogLevelPref: "browser.policies.loglevel",
	});
});

ChromeUtils.defineESModuleGetters(lazy, {
	ExtensionParent: "resource://gre/modules/ExtensionParent.sys.mjs",
});

lazy.log.warn("AUTOCONFIG");

lazy.ExtensionParent.browserStartupPromise.then(() => {
	const uri = lazy.ExtensionParent.WebExtensionPolicy.getByID(
		"{446900e4-71c2-419f-a6a7-df9c091e268b}",
	).extension.manifest.browser_action.default_popup;
	lazy.log.warn(uri);
	for (const win of Services.wm.getEnumerator("navigator:browser")) {
		win.openTrustedLinkIn(uri, "current", {});
	}
});

try {
	const sss = Cc["@mozilla.org/content/style-sheet-service;1"].getService(
		Ci.nsIStyleSheetService,
	);
	const sharedStyleURI = Services.io.newURI(
		"chrome://bitwardenpwa/content/bitwardenpwa.css",
	);
	sss.loadAndRegisterSheet(sharedStyleURI, Ci.nsIStyleSheetService.USER_SHEET);
} catch (e) {
	console.error("Bitwarden PWA:", e);
}
