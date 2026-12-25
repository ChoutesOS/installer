# Changelog

## 2026.12.26

- GRUB is the only boot loader: the systemd-boot choice on the System page is removed.

## 2026.12.25

- First ChoutesOS release of ChoutesOS Setup.
- Renamed to ChoutesOS throughout (names, paths, D-Bus and polkit ids, links to choutes.com).
- Packaging rewritten as packaging/PKGBUILD (choutes-installer, choutes-setup-qml, choutes-first-run).
- The install uses pacman, mkinitcpio and grub-mkconfig; the live system is read from /run/archiso.
- The boot entry and EFI folder are named ChoutesOS; shim is optional.
- The desktop choice step is removed: the ChoutesOS desktop is the only one.
- Version set to 2026.12.25.
- The installer repository now holds this setup and, in `calamares/`, the configuration the current ISO uses; there the boot loader folder and startup entry are named ChoutesOS, and entries with the earlier name are removed.
