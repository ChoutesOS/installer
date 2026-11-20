<p align="center">
  <img src="https://raw.githubusercontent.com/Choutes-Project/.github/main/assets/banner.png" alt="Choutes Project" width="100%">
</p>

<p align="center">
  <a href="https://choutes.com"><b>Website</b></a> &nbsp;&middot;&nbsp;
  <a href="https://discord.gg/nYdsKv7Fra"><b>Discord</b></a> &nbsp;&middot;&nbsp;
  <a href="https://sociabuzz.com/choutesproject/tribe"><b>Donate</b></a>
</p>

# choutes-calamares-config

Configuration, branding, and slideshow for the [Calamares](https://calamares.io) installer used by Choutes Project.

## Status

This configuration is used by the installer of Choutes Project 2026.11.06, the first release. Changes reach new images; installed systems are not affected by it.

## Repository layout

| Path | Contents |
| --- | --- |
| `settings.conf` | The installer sequence |
| `modules/` | Module configuration (welcome, partitioning, users, boot loader, and the Choutes Project shell steps) |
| `scripts/` | Steps that run inside the new system (boot configuration, hardware setup, boot menu for other operating systems, root lock, Btrfs snapshots, application verification) |
| `branding/choutes/` | Calamares branding: logo, icon, colours, stylesheet, the sidebar, navigation bar, and Network page (QML), and the slideshow |

The files are packaged as `choutes-calamares-config` by [choutes-pkgs](https://github.com/Choutes-Project/choutes-pkgs), which pins an exact commit of this repository.

## Defaults

- Btrfs with subvolumes, zstd compression, and `noatime` (ext4 and XFS are available, also with `noatime`), automatic partitioning offers disk encryption.
- Hardware setup: the installer keeps only the processor microcode of the processor vendor, removes the guest tools of virtual machines on real hardware (and keeps only the matching ones in a virtual machine), enables switcheroo-control on computers with two graphics processors, and enables weekly TRIM. What it found is written to the installation log.
- No account is created during installation. At the first start, [Plasma Setup](https://invent.kde.org/plasma/plasma-setup) asks for the language, keyboard, time zone, network, computer name, and creates the first account (with administrator rights and the `gamemode` group, so GameMode can raise the priority of games).
- On the installation medium the installer opens as soon as the computer starts. On the last page the only button is Restart Now; before the computer restarts, the boot splash asks to remove the installation medium.
- Startup shows only the Choutes Project boot splash: the kernel options are `quiet splash loglevel=3 rd.udev.log_level=3 vt.global_cursor_default=0`.
- Kernels: `linux-choutesproject-lts` (built for every x86-64 processor) is on the medium and is installed on every computer; on x86-64-v3 processors the installation needs the internet and adds `linux-choutesproject`, which becomes the default. `linux-lts` (Arch Linux) stays installed as the fallback in the boot menu.
- Requirements checked on the welcome page: 40 GB of storage and 3 GB of memory (Choutes Project itself needs at least 4 GB; see https://help.choutes.com/system-requirements.html).
- GRUB for UEFI and BIOS. The boot menu is hidden during normal startup; hold `Shift` or press `Esc` right after the firmware logo to show it and choose the LTS kernel or a fallback entry. When another operating system such as Windows is found during installation, the menu is shown at every startup instead. The firmware boot menu is not affected.
- Snapshots with Snapper on Btrfs installations.
- No internet connection is required. The Network page offers to install offline or to connect first (a Wi-Fi list from Plasma network management, or a network cable); the applications and packages are copied from the installation medium, and the installer checks that every mandatory application of the Choutes Project manifest is present before it reports success.
- No swap partition by default; the system uses compressed memory (zram).


## Help and bug reports

Questions, bug reports, and ideas are handled on the [Choutes Project Discord server](https://discord.gg/nYdsKv7Fra). To contribute, read the [contributing guide](https://github.com/Choutes-Project/.github/blob/main/CONTRIBUTING.md).

## Independence

Choutes Project is an independent project and is not affiliated with Arch Linux.

## License

Source code and documentation in this repository are licensed under the GNU General Public License, version 3 or (at your option) any later version. See [LICENSE](LICENSE).

The Choutes Project name, logo and wallpapers are not covered by that license.

---

<sub>© 2026 Choutes Project. All rights reserved. Choutes Project and the Choutes Project logo are trademarks of Choutes Project.</sub>
