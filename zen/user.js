// Zen reads this file every time it starts. Linked into the profile by setup.sh

// Load userChrome.css
user_pref("toolkit.legacyUserProfileCustomizations.stylesheets", true);

// See-through window and pages
user_pref("zen.widget.linux.transparency", true);
user_pref("browser.tabs.allow_transparent_browser", true);

// Websites follow the desktop's light or dark setting
user_pref("layout.css.prefers-color-scheme.content-override", 2);
user_pref("zen.view.window.scheme", 2);
