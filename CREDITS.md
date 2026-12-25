# Credits

ChoutesOS Setup is based on the open-source `installer` project of Raye Linux:
https://github.com/Raye-Linux/installer

Original work: copyright 2026 Raye Linux (techoraye and contributors).
License: GPL-3.0-or-later; artwork CC-BY-SA-4.0. The license texts are in `LICENSE`.
The copyright lines at the top of each source file are kept as they were.

## Changes made by ChoutesOS

Modified by ChoutesOS on 25 December 2026:

- Renamed to ChoutesOS throughout (names, paths, D-Bus and polkit ids, links to choutes.com).
- Packaging rewritten as packaging/PKGBUILD (choutes-installer, choutes-setup-qml, choutes-first-run).
- The install uses pacman, mkinitcpio and grub-mkconfig; the live system is read from /run/archiso.
- The boot entry and EFI folder are named ChoutesOS; shim is optional.
- The desktop choice step is removed: the ChoutesOS desktop is the only one.
- Version set to 2026.12.25.

ChoutesOS's changes are released under the same license as the original work.
