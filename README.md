<p align="center">
  <img src="https://raw.githubusercontent.com/ChoutesOS/.github/main/assets/banner.png" alt="ChoutesOS" width="100%">
</p>

<p align="center">
  <a href="https://choutes.com"><b>Website</b></a> &nbsp;&middot;&nbsp;
  <a href="https://discord.gg/nYdsKv7Fra"><b>Discord</b></a> &nbsp;&middot;&nbsp;
  <a href="https://sociabuzz.com/choutesos/donate"><b>Donate</b></a>
</p>

# choutesos-calamares-config

Configuration, branding, and slideshow for the [Calamares](https://calamares.io) installer used by ChoutesOS.

## Status

This configuration is used by the installer of ChoutesOS 2026.11.05, the first release. Changes reach new images; installed systems are not affected by it.

## Repository layout

| Path | Contents |
| --- | --- |
| `settings.conf` | The installer sequence |
| `modules/` | Module configuration (welcome, partitioning, users, boot loader, and the ChoutesOS shell steps) |
| `scripts/` | Steps that run inside the new system (boot configuration, hardware setup, boot menu for other operating systems, root lock, Btrfs snapshots, application verification) |
| `branding/choutesos/` | Calamares branding: logo, icon, colours, stylesheet, the sidebar, navigation bar, and Network page (QML), and the slideshow |

The files are packaged as `choutesos-calamares-config` by [choutes-pkgs](https://github.com/ChoutesOS/choutes-pkgs), which pins an exact commit of this repository.

## Defaults

- Btrfs with subvolumes, zstd compression, and `noatime` (ext4 and XFS are available, also with `noatime`), automatic partitioning offers disk encryption.
- Hardware setup: the installer keeps only the processor microcode of the processor vendor, removes the guest tools of virtual machines on real hardware (and keeps only the matching ones in a virtual machine), enables switcheroo-control on computers with two graphics processors, and enables weekly TRIM. What it found is written to the installation log.
- No account is created during installation. At the first start, [Plasma Setup](https://invent.kde.org/plasma/plasma-setup) asks for the language, keyboard, time zone, network, computer name, and creates the first account (with administrator rights and the `gamemode` group, so GameMode can raise the priority of games).
- On the installation medium the installer opens full screen as soon as the computer starts. On the last page the only button is Restart Now; before the computer restarts, the boot splash asks to remove the installation medium.
- Startup shows only the ChoutesOS boot splash: the kernel options are `quiet splash loglevel=3 rd.udev.log_level=3 vt.global_cursor_default=0`.
- Kernels: the XanMod kernel (`linux-xanmod-linux-bin-x64v2`, prebuilt by the XanMod project) is the default, and the Arch Linux LTS kernel (`linux-lts`) is installed as a recovery kernel. On processors without x86-64-v2, which the XanMod kernel needs, the LTS kernel becomes the default entry.
- Requirements checked on the welcome page: 40 GB of storage and 4 GB of memory.
- GRUB for UEFI and BIOS. The boot menu is hidden during normal startup; hold `Shift` or press `Esc` right after the firmware logo to show it and choose the LTS kernel or a fallback entry. When another operating system such as Windows is found during installation, the menu is shown at every startup instead. The firmware boot menu is not affected.
- Snapshots with Snapper on Btrfs installations.
- No internet connection is required. The Network page offers to install offline or to connect first (a Wi-Fi list from Plasma network management, or a network cable); the applications and packages are copied from the installation medium, and the installer checks that every mandatory application of the ChoutesOS manifest is present before it reports success.
- No swap partition by default; the system uses compressed memory (zram).


## Help and bug reports

Questions, bug reports, and ideas are handled on the [ChoutesOS Discord server](https://discord.gg/nYdsKv7Fra). To contribute, read the [contributing guide](https://github.com/ChoutesOS/.github/blob/main/CONTRIBUTING.md).

## Independence

ChoutesOS is an independent project and is not affiliated with Arch Linux.

## License

Source code and documentation in this repository are licensed under the GNU General Public License, version 3 or (at your option) any later version. See [LICENSE](LICENSE).

The ChoutesOS name, logo and wallpapers are not covered by that license.

---

<sub>ChoutesOS is copyrighted since 2026 by the ChoutesOS project. The ChoutesOS name, logo, and artwork are trademarks of the ChoutesOS project. All rights reserved.<br>
Linux® is the registered trademark of Linus Torvalds in the U.S. and other countries. Arch Linux, KDE, and Plasma are trademarks of their respective owners.</sub>
