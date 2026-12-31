# Dashboard theme on Unraid

Jellyfin's dashboard doesn't load custom CSS, only themes from files on the server. New themes can't be added to its list, so 'dashboard/theme.css' takes the place of the built-in WMC theme. It loads the same 'oldworld.css' from GitHub as the rest of the interface, so this only has to be done once.

The main interface is set up separately, see the Jellyfin section of the [main README](../README.md#jellyfin).

These steps are for the LinuxServer.io image, with a container named 'Jellyfin' and its appdata in '/mnt/user/appdata/jellyfin'. In the official image, the web interface is in '/jellyfin/jellyfin-web' instead of '/usr/share/jellyfin/web'.

## 1. Download the file

Do this before adding the mount. If the file is missing, Docker creates a folder in its place. On the server:

```
F=/mnt/user/appdata/jellyfin/oldworld-dashboard.css
curl -fL -o "$F" https://raw.githubusercontent.com/mkavanagh-23/hypr-framework/main/jellyfin/dashboard/theme.css
chmod 644 "$F"
cat "$F"
```

It should show a comment and two '@import' lines.

## 2. Add the mount

This restarts Jellyfin. In Unraid's web interface:

1. Open the Docker tab, click the Jellyfin icon, and choose Edit
2. At the bottom, click 'Add another Path, Port, Variable, Label or Device'
3. Fill in the fields below. Type the host path, as the file picker may only offer folders
4. Click Add, then Apply

| Field | Value |
| --- | --- |
| Config Type | Path |
| Name | OldWorld dashboard theme |
| Container Path | `/usr/share/jellyfin/web/themes/wmc/theme.css` |
| Host Path | `/mnt/user/appdata/jellyfin/oldworld-dashboard.css` |
| Access Mode | Read Only |

Check it on the server. This should show the same lines as step 1:

```
docker exec Jellyfin cat /usr/share/jellyfin/web/themes/wmc/theme.css
```

## 3. Select the theme

1. In Jellyfin, click your profile picture and open Settings > Display
2. Set Server Dashboard theme to WMC, and leave Theme on Dark
3. Save, open the dashboard, and reload it without the cache (Ctrl + Shift + R)

Jellyfin saves this per user, so each admin has to set it once.

## If the dashboard has the wrong colors

- **The check in step 2 shows a long stylesheet, or an error:** the mount isn't active, or an update moved the web interface. Correct the container path.
- **It shows the right lines:** the dashboard theme isn't set to WMC, or the browser still has the old file.
- **Changed colors don't show up:** jsDelivr keeps a file for up to 12 hours, and browsers for up to 7 days.
