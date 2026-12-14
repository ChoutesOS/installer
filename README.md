# choutes-calamares-config

The configuration, branding, and slideshow of the ChoutesOS installer, based on
[Calamares](https://calamares.io). This repository is private.

The files are packaged as `choutes-calamares-config` by [choutes-pkgs](https://github.com/ChoutesOS/choutes-pkgs),
which pins an exact commit of this repository. Changes reach new images only; installed systems are not
affected.

## Layout

| Path | Contents |
| --- | --- |
| `settings.conf` | The installer sequence |
| `modules/` | Module configuration: welcome, partitioning, users, boot loader, and the ChoutesOS shell steps |
| `scripts/` | Steps that run inside the new system: boot configuration, hardware setup, other operating systems in the boot menu, root lock, Btrfs snapshots, and the application check |
| `branding/choutes/` | Logo, icon, colours, stylesheet, the sidebar, navigation bar, and Network page (QML), and the slideshow |

## Defaults

- **File system:** Btrfs with subvolumes, zstd compression, and `noatime`; ext4 and XFS are also available.
  Automatic partitioning offers disk encryption. Snapper snapshots on Btrfs.
- **Memory:** no swap partition; the system uses compressed memory (zram).
- **Requirements checked:** 40 GB of storage and 3 GB of memory. ChoutesOS itself needs at least 4 GB; see
  [system requirements](https://help.choutes.com/system-requirements.html).
- **Network:** not required. The Network page offers to install offline or to connect first (Wi-Fi or cable).
  Applications and packages are copied from the medium, and the installer checks that every required
  application is present before it reports success.
- **Hardware setup:** keeps only the microcode of the processor vendor, keeps virtual machine guest tools only in
  a virtual machine, enables switcheroo-control on computers with two graphics processors, and enables weekly
  TRIM. The findings are written to the installation log.
- **Accounts:** none are created during installation. At the first start,
  [Plasma Setup](https://invent.kde.org/plasma/plasma-setup) creates the first account, with administrator
  rights and the `gamemode` group.
- **Kernels:** XanMod (`linux-xanmod-linux-bin-x64v2`) is the default and the Arch Linux LTS kernel
  (`linux-lts`) is the recovery kernel. On processors without x86-64-v2, the LTS kernel becomes the default.
- **Boot:** GRUB for UEFI and BIOS, with only the ChoutesOS boot splash at startup
  (`quiet splash loglevel=3 rd.udev.log_level=3 vt.global_cursor_default=0`). The menu is hidden; hold `Shift`
  or press `Esc` after the firmware logo to show it. When another operating system such as Windows is found,
  the menu is shown at every startup.
- **Last page:** the only button is Restart Now; the boot splash asks to remove the installation medium.

## Help

Questions and bug reports: [Discord](https://discord.gg/nYdsKv7Fra). Contributing:
[contributing guide](https://github.com/ChoutesOS/.github/blob/main/CONTRIBUTING.md).

## License

GNU General Public License, version 3 or (at your option) any later version. See [LICENSE](LICENSE). The
ChoutesOS name, logo, and wallpapers are not covered by that license.

<sub>Developed by Choutes Project. ChoutesOS is not affiliated with Arch Linux.</sub>
