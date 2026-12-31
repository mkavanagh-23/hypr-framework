# Dotfiles

Arch Linux, Hyprland (configured in Lua), Quickshell bar, Ghostty, zsh. Everything is themed with OldWorld colors in a dark and a light mode that can be switched at any time. `README.md` covers installing and per-app setup; this file is about changing things.

These are the live configs of a desktop that is in use. Most edits take effect as soon as the file is saved.

## Layout

| Path | Contents |
| --- | --- |
| `dotfiles/<package>/` | Stow packages. Each one mirrors `$HOME` |
| `zen/`, `betterbird/` | Themes linked into a profile by their own `setup.sh`, as profile folder names are random |
| `unraid/` | Theme for Unraid's web interface, which the server's pages load from GitHub through jsDelivr |
| `qbittorrent/` | Theme for qBittorrent's web interface, and the script that builds a themed copy of it. The copy (`webui/`) is gitignored |
| `jellyfin/` | Theme for Jellyfin's web interface, loaded like the one for Unraid, and a theme file for its dashboard |
| `gtk4-oldworld/` | Sources and build script for the GTK4 theme |
| `system/` | Backup of the GRUB, Plymouth and console (TTY) setup, which isn't linked and doesn't follow the mode. See its `README.md`. The repo is public: no disk IDs, keys or kernel command line |
| `third_party/` | Submodules: `sunrise` (GTK3 base), `kanagawa` (GTK4 base, needed by the build), `framework-penguin` (Plymouth theme) |
| `install.sh`, `stow_all.sh` | New machine setup, and linking all packages again |

## Stow

Stow links a whole directory if it doesn't exist in `$HOME` yet, and otherwise only the items inside it. So there are two cases:

- **Linked as a directory:** most of `~/.config/<app>`, `~/.local/share/rofi`, `~/Pictures/Wallpapers`. New files in the repo are live immediately. Files that apps write there also land in the repo, so gitignore them if they're generated.
- **Real directory with a link per item:** `~/.scripts`, `~/.config/cider`, `~/.config/BetterDiscord/themes`, `~/.config/ArtCraft/themes/library`, `~/.local/share/{themes,icons,color-schemes,applications}`, `~/.oh-my-zsh/custom/plugins`. After adding, renaming or removing something, link again:

```
stow --dir="$HOME/.dotfiles/dotfiles" --target="$HOME" --restow <package>
```

Check with `readlink -f <path>` when unsure. Edit the file in the repo, and don't replace a link in `$HOME` with a real file.

## Theme switching

`~/.scripts/theme-switch.sh light|dark|toggle|status|refresh` (in the `scripts` package) does all the switching. It is run by right-clicking the time in the bar, and by `systemmenu.sh`. `refresh` applies the saved mode to hyprpaper and mako again after a login or when a monitor is connected.

The mode is saved in `~/.local/state/oldworld/mode` as `light` or `dark`. Dark is the default if the file is missing. The path is fixed, as not every config that reads it can expand variables.

Rules to keep:

- **Switching must never change a file tracked by git.** Put generated files in `~/.local/state/oldworld/`, or gitignore them.
- **Anything generated has to be created by `theme-switch.sh`**, which `install.sh` runs once. Otherwise it's missing on a new machine.
- **Don't change dark mode by accident** when working on light mode, and test both.
- The script must also work without a running Hyprland, bar or mako.

### How each app follows the mode

| App | Mechanism | Colors in (under `dotfiles/` unless noted) |
| --- | --- | --- |
| Quickshell | Watches the mode file | `quickshell/.../desktopBar/theme/Theme.qml` |
| Neovim | Watches the mode file | `nvim/.../lua/config/theme.lua` (light), the oldworld.nvim plugin (dark) |
| Vim | Checks the mode file once a second | `vim/.config/vim/colors/oldworld.vim`, keep its light colors the same as Neovim's |
| Hyprland | Script reloads `lua/theme.lua`, which reads the mode through `lua/mode.lua` | `hypr/.../lua/theme.lua` |
| hyprlock | `lock.sh` picks the config | `hyprlock.conf`, `hyprlock-light.conf`, shared `hyprlock-layout.conf` |
| hyprpaper | Script sends the wallpapers over IPC | `hyprpaper.conf`, `hyprpaper-light.conf` |
| mako | `light` mode turned on or off | `mako/.config/mako/config` |
| Rofi | Optional `?import` of links in the state folder, which only exist in light mode | `rofi/.local/share/rofi/themes/colors/`, icons in `rofi/.config/rofi/light.rasi` |
| btop | `themes/current.theme` link, then a signal | `btop/.../themes/` |
| Claude Code | Script copies the theme to `~/.claude/themes/oldworld.json`, which is watched | `claude/.local/share/claude-themes/` |
| Hyprland dialogs (`hyprpolkitagent`, `hyprpwcenter`) | Script writes `~/.config/hypr/hyprtoolkit.conf`, which is watched | `hypr/.../hyprtoolkit-{dark,light}.conf` |
| mpv | A Lua script watches the mode file | `mpv/.../scripts/oldworld.lua` |
| qimgv | Script copies the theme to `~/.config/qimgv/theme.conf`, and sets the opacity in `qimgv.conf`. Only read when it starts | `qimgv/.local/share/qimgv-themes/` |
| PhotoCraft and other Craft apps | Desktop setting, one theme file for both modes. Script selects it if no theme was chosen yet | `artcraft/.config/ArtCraft/themes/library/oldworld.json` |
| Starship, bat, fzf, syntax highlighting | `_oldworld_theme` in `.zshrc`, before each prompt | `.zshrc`, `starship.toml`, `bat/.../themes/` |
| File names in `ls`, completions, `fd` | Terminal colors, set once through `LS_COLORS` and `EZA_COLORS` | `.zshrc` |
| Ghostty | Desktop setting (`theme = light:…,dark:…`) | `ghostty/.../themes/` |
| tmux | Asks the terminal, and picks its `dark-theme-*` or `light-theme-*` colors. Use names like `themeyellow` in styles, not hex codes | `tmux/.tmux.conf` |
| PowerShell | Terminal colors, and `#6c6874` for dim text | `powershell/.config/powershell/profile.ps1` |
| tms (tmux project picker) | Terminal colors | `tms/.config/tms/config.toml` |
| yazi | Terminal background | `yazi/.../flavors/` |
| GTK4 | Desktop setting, through a media query in `gtk.css` | `gtk4-oldworld/palette-{dark,light}.scss` in the repo root |
| GTK3 | gsettings `gtk-theme` | `gtk/.local/share/themes/Sunrise-Compact-{Dark,Light}` for colors, `gtk/.config/gtk-3.0/gtk.css` for rules |
| Icons | gsettings `icon-theme`, and an `OldWorld-Icons` link for Qt | Papirus-Dark, Papirus-Light |
| Qt and KDE | `Kvantum/Current` link and a generated `~/.config/kdeglobals`. Only read when an app starts | `qt/.config/Kvantum/OldWorld{,Light}`, `qt/.local/share/color-schemes/` |
| Cider | Desktop setting, one CSS file for both modes | `cider/.../themes/topbar-glass.css` |
| Discord | Desktop setting, one BetterDiscord theme for both modes | `betterdiscord/.../themes/oldworld.theme.css` |
| LocalSend | Desktop setting. Only takes one accent color, `F5A191`, and derives the rest, so backgrounds are solid and slightly red | Its own settings, which also hold a private key: never add them to the repo |
| Collabora Office | Desktop setting, only read when it starts. `collabora.sh` adds one CSS file for both modes. Can't have a see-through window | `collabora/.local/share/collabora-theme/oldworld.css` |
| Zen, Betterbird | Desktop setting | `zen/`, `betterbird/` in the repo root |
| Bitwarden in Zen | Desktop setting, while its own theme is set to System. Colors its popup, login window and autofill menu, with solid backgrounds | `zen/userContent.css` in the repo root |
| Dark Reader, Tampermonkey, Zen Internet, uBlock Origin and SponsorBlock in Zen | Desktop setting | `zen/userContent.css` in the repo root |
| Unraid | Desktop setting, through the browser. One CSS file for both modes | `unraid/oldworld.css` in the repo root |
| qBittorrent WebUI | Desktop setting, through the browser, while its color scheme is Auto. One CSS file for both modes | `qbittorrent/oldworld.css` in the repo root, icons in `qbittorrent/build.sh` |
| Jellyfin | Desktop setting, through the browser. One CSS file for both modes. Zen makes it see-through | `jellyfin/oldworld.css` in the repo root |

"Desktop setting" is `org.gnome.desktop.interface color-scheme` in gsettings, which apps receive through the XDG portal.

## Colors

Dark is based on [oldworld.nvim](https://github.com/dgox16/oldworld.nvim), which has no light variant. Light was derived from it by keeping each hue and darkening it until it's readable on a light background.

| | Dark | Light |
| --- | --- | --- |
| Background | `#161617` | `#edebf0` |
| Raised | `#1b1b1c` | `#f7f6f9` |
| Selected | `#27272a` | `#dbd8e0` |
| Border | `#3b3b3e` | `#c4c0cb` |
| Text | `#c9c7cd` | `#27272a` |
| Secondary text | `#9f9ca6` | `#56525e` |
| Dim | `#6c6874` | `#6c6874` |
| Red | `#ea83a5` | `#973254` |
| Orange (accent) | `#f5a191` | `#8f3f30` |
| Yellow | `#e6b99d` | `#7e4a2a` |
| Green | `#90b99f` | `#3c5f48` |
| Cyan | `#85b5ba` | `#375d61` |
| Blue | `#92a2d5` or `#9ca2cf` | `#3c539d` |
| Purple | `#aca1cf` | `#5c4b94` |
| Magenta | `#e29eca` | `#933171` |

**Transparency:** see-through backgrounds are 54% in dark mode and 65% in light mode, everywhere. Hyprland keeps windows opaque and only adds the blur, so an app has to draw its own see-through background. Paint it in one layer, as stacked layers add up. This includes dialog windows, such as the password prompt. Text, buttons, menus and tooltips stay solid or nearly so, except the tooltips and tray menus of the bar, which are as see-through as the bar itself.

## Theming another app

1. Find out how the app can follow the mode, preferring the first that works:
   1. It follows the desktop setting by itself, with a dark and a light theme or a `prefers-color-scheme` query.
   2. It watches or reads the mode file.
   3. `theme-switch.sh` changes a gitignored link or a generated file, then tells the app to reload. Add an `apply_<app>` function and call it at the end of the script.
2. Add the light colors next to the dark ones, named `oldworld-light` or similar.
3. Make the window background see-through in both modes, as described under Transparency. This is part of theming an app, not an extra: look for an opacity setting, or a background color that accepts alpha. If the app can't do it, say so instead of leaving it out silently, and don't fade the whole window with a Hyprland rule unless asked, as that fades the text too.
4. Toggle several times with the app open, and once more after restarting it. Look at selected rows, disabled items, menus and dialogs, where fixed colors tend to hide. Check the opacity with a screenshot of the screen area (`grim -g`), as capturing only the window (`grim -T`) doesn't show the blur behind it.
5. Run `git status` after toggling. It should show only your own changes.
6. Add packages to `install.sh` and `README.md`, and the app to the table above.

## Pitfalls

- **Ghostty** blends opacity differently, so the background in `themes/oldworld-light` is `#bbbabd` on purpose. It shows as `#edebf0`.
- **GTK4:** `oldworld-dark.css` and `oldworld-light.css` are built. Change the files in `gtk4-oldworld/` and run `build.sh` (needs `sassc`). `gtk-dark.css` is a link to `gtk.css`, so writing to one changes both.
- **Terminal dark gray** (color 8, code 90) is nearly invisible in dark mode. Use `#6c6874` for dim text, which works in both modes.
- **Monospace font:** `fontconfig/.config/fontconfig/fonts.conf` makes GeistMono the default. Qt and GTK have their own setting, in `qt5ct.conf`, `qt6ct.conf` and `theme-switch.sh`.
- **Hyprland** reloads when a file is saved. `theme-switch.sh` avoids `hyprctl reload`, as that turns the internal display back on when the lid is closed. Check `hyprctl configerrors` after editing.
- **Hyprland dialogs:** a program that started while `hyprtoolkit.conf` didn't exist doesn't notice it being created. Run `systemctl --user restart hyprpolkitagent` once if the password prompt has the wrong colors.
- **mpv:** the bars around a video stay solid black in both modes, on purpose. Hyprland can't blur the video behind the controls, so `shaders/bar-blur.glsl` does, and `oldworld.lua` only loads it while the control bar covers part of the video. In fullscreen, Hyprland switches the display to HDR (`render:cm_auto_hdr`), which changes the colors in screenshots.
- **kdeglobals** is generated. Change the color schemes instead, then run `~/.scripts/theme-switch.sh "$(~/.scripts/theme-switch.sh status)"`.
- **bat** needs `bat cache --build` after a theme changes. The yazi flavors link to bat's theme files.
- **Cider** overwrites its config while it runs. Quit it fully before running `cider-apply-css.sh`.
- **Discord** class names end in a random part that changes with updates, so set its CSS variables where possible and only match the start of a class. The see-through part only applies with BetterDiscord's Transparency setting, which needs a restart. After editing the theme, run `touch -h ~/.config/BetterDiscord/themes/oldworld.theme.css` to reload it, as BetterDiscord doesn't notice changes behind a link. `~/.scripts/discord.sh` starts Discord and restores BetterDiscord if an update removed it.
- **Zen and Betterbird** only read their CSS at startup. Their profiles hold logins and mail: close the app and make a backup before changing anything in a profile, and test on a separate profile.
- **Bitwarden** builds its colors from numbered CSS variables, which an update can rename. Its login window can't be see-through: Zen gives windows opened by extensions an opaque base, even with every background in `userChrome.css` removed. `windowrules.lua` makes that window float. The bar that offers to save a login sets its colors in JavaScript, so it isn't themed. The autofill menu below login fields is a page of its own with fixed colors, so it has its own rules. It comes in two versions, picked by Bitwarden's server (the `lit-inline-menu-components` flag), and both are themed. The newer one has random class names, so match its `data-` attributes. Its frames and the pages in them need the same `color-scheme`, or Zen fills them with white.
- **Dark Reader** has fixed colors, so its part of `zen/userContent.css` is written by `zen/build-dark-reader.py` from the installed extension. Change the script, not that part. Keep all of it in one file, as Zen doesn't load an `@import` through the linked profile. **Tampermonkey** isn't open source, so its rules are written by hand: don't copy its stylesheet into the repo. Its Default layout adds a `dark` class by itself, only when a page loads, so test with a fresh load as well as a live switch.
- **uBlock Origin and SponsorBlock** have color variables, which `zen/userContent.css` sets by the desktop's mode, so their own light and dark settings do nothing. SponsorBlock's notices and buttons on YouTube are part of the page, and aren't themed.
- **Unraid:** changes only show after a push, and jsDelivr keeps a branch for up to 12 hours and browsers for up to 7 days. Use a commit hash instead of `main` in the URL to test. The ThemeUI plugin copies button colors into each element, so those have to use `light-dark()` to follow the mode, and charts only change after reloading the page.
- **qBittorrent:** never edit `qbittorrent/webui/`, as `build.sh` replaces it. After changing the theme, build it and copy it to the server again. The WebUI loads some of its own styles again when a dialog opens, after the theme, so rules for tabs and lists need `:root` in front to win. `build.sh` also edits a few official files, and warns if an update removed what it looks for.
- **Jellyfin:** loaded through jsDelivr, so the delays described for Unraid apply. The dashboard ignores custom CSS, so `jellyfin/dashboard/theme.css` replaces the built-in WMC theme there and imports the same file: only change colors in `oldworld.css`. Variables ending in `Channel` hold the start of a relative color, not numbers. Controls over video and pictures stay dark in both modes, through `color-scheme: dark`. Class names starting with `css-` change with updates, so match the `Mui` ones.
- **Claude Code:** `~/.claude/themes/oldworld.json` is generated, so editing it there or in `/theme` is lost at the next switch. Never put a `.claude` folder in a stow package: on a new machine stow would link all of `~/.claude`, and its credentials would land in the repo.
- **Craft apps** can't have a see-through window: their theme format refuses surfaces with alpha. One unknown color name makes them refuse the whole file, and names differ between versions, so only use names that the installed apps' built-in themes use. ArtCraft Launcher needs 0.21.3 or later, and doesn't follow the theme shared by the other apps while its "ThemeCraft sync" flag is off. Its own choice is `theme_source:Mine,own_theme:Some("oldworld")` in `~/.local/share/ai.storyteller.artcraft-launcher/app.ron`, which it overwrites while it runs.
- **Collabora Office** only reads CSS from `/usr/share/coolwsd`, so `collabora.sh` uses `bwrap` to show it copies of two files with the theme added. Nothing in `/usr` changes. An update can rename colors or files: if a file is gone, it starts without the theme. A second start is handed to the window that's already open, so close it fully before testing (its process is called `main`, find it with `pgrep -f '^coda-qt'`).
- **Clipboard history:** `clipboard.sh` keeps it in `$XDG_RUNTIME_DIR/clipboard`, never on disk, as it can hold passwords. A copy of empty text also removes the newest entry, because that's how browser extensions clear a password.
- **Papirus** folder colors are set with `papirus-folders`, outside this repo, and are the same in both modes.
