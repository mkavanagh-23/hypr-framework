# Boot theme

Backup of the GRUB, Plymouth and console (TTY) setup. These files belong to root, so stow doesn't link them. After changing one on the system, copy it here by hand.

| Path | Contents |
| --- | --- |
| `files/` | Config files, by their path on the system |
| `grub-theme/turtle/` | GRUB theme, installed in `/efi/grub/themes`. Based on [Elegant](https://github.com/vinceliuice/Elegant-grub2-themes) by vinceliuice (GPL-3.0), with a different background, logo and info image |
| `plymouth-images/` | Changed images for [framework-penguin](https://github.com/ygurin/framework-penguin), which is a submodule in `third_party/` |
| `boot-theme.sh` | Compares the backup with the system, or restores it |

**This repo is public.** Never add `/etc/kernel/cmdline`, keys, or IDs of disks. `40_custom` has `@ESP_UUID@` in place of the EFI partition's ID, and the script fills it in.

## Check

```
sudo ~/.dotfiles/system/boot-theme.sh check
```

## Restore

This expects the EFI partition on `/efi`, unified kernel images in `/efi/EFI/Linux`, and Secure Boot keys made with `sbctl`. The packages needed are `grub`, `plymouth` and `sbctl`.

1. Run `git submodule update --init third_party/framework-penguin`
2. Run `sudo ~/.dotfiles/system/boot-theme.sh restore`
3. Check that the names of the kernel images in `/etc/grub.d/40_custom` exist in `/efi/EFI/Linux`
4. Add `plymouth` to `HOOKS` in `/etc/mkinitcpio.conf`, before `sd-encrypt`, and `quiet splash` to `/etc/kernel/cmdline`
5. Run `sudo mkinitcpio -P` to rebuild the kernel images
6. Run `sudo update-grub-efi` to install, configure and sign GRUB

Have a bootable USB drive ready, as a mistake in the last steps can stop the computer from starting.

## Console colors

`/etc/vtrgb` has the 16 colors, in the order of the terminal's palette. The first is the background and the eighth is the text. The console is dark in both modes, like GRUB and Plymouth. `vtrgb.service` loads the colors at boot, before the login prompt. Enable it once after restoring:

```
sudo systemctl daemon-reload
sudo systemctl enable --now vtrgb.service
```
