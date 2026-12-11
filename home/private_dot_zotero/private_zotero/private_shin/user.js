// Zotero prefs for the shin profile, applied on every start. Like LibreWolf's, the
// profile has a fixed name so chezmoi can put chrome/ in it: ../profiles.ini points
// Zotero at it, and chezmoi only writes that when it's missing. The library itself
// lives in ~/Zotero, not here.

// chrome/userChrome.css (the app) and chrome/userContent.css (the PDF reader and
// note editor): shin colors on Zotero's dark mode.
user_pref("toolkit.legacyUserProfileCustomizations.stylesheets", true);
user_pref("browser.theme.toolbar-theme", 0); // dark
user_pref("ui.systemUsesDarkTheme", 1);

// PDF pages as they are, like zathura; the reader's View > Appearance can still
// switch them to dark until the next start.
user_pref("extensions.zotero.reader.darkTheme", "");
