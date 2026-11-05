<p align="center">
  <img src="https://raw.githubusercontent.com/ChoutesOS/.github/main/assets/banner.png" alt="ChoutesOS" width="100%">
</p>

<p align="center">
  <a href="https://choutes.com">Website</a> &middot;
  <a href="https://github.com/ChoutesOS/choutesos/discussions">Discussions</a> &middot;
  <a href="https://discord.gg/nYdsKv7Fra">Discord</a> &middot;
  <a href="https://github.com/ChoutesOS/choutesos/issues/new/choose">Report an issue</a> &middot;
  <a href="https://github.com/ChoutesOS/.github/blob/main/CONTRIBUTING.md">Contributing</a> &middot;
  <a href="https://sociabuzz.com/choutesos/donate">Donate</a>
</p>
<p align="center">
  <img alt="License: GPL-3.0-or-later" src="https://img.shields.io/badge/license-GPL--3.0--or--later-5B18E5">
  <img alt="Based on Arch Linux" src="https://img.shields.io/badge/based%20on-Arch%20Linux-9660F8">
  <img alt="Desktop: KDE Plasma" src="https://img.shields.io/badge/desktop-KDE%20Plasma-26223C">
  <a href="https://discord.gg/nYdsKv7Fra"><img alt="Join the Discord server" src="https://img.shields.io/badge/chat-Discord-9660F8"></a>
  <a href="https://sociabuzz.com/choutesos/donate"><img alt="Donate" src="https://img.shields.io/badge/donate-Sociabuzz-5B18E5"></a>
</p>

# choutesos-calamares-config

Configuration, branding, and slideshow for the [Calamares](https://calamares.io) installer used by ChoutesOS.

## Status

The configuration is under development. The installer has not been released yet; development builds are tested in virtual machines (UEFI and BIOS). Release information will be announced in the [official hub](https://github.com/ChoutesOS/choutesos) when a first image is published.

## Repository layout

| Path | Contents |
| --- | --- |
| `settings.conf` | The installer sequence |
| `modules/` | Module configuration (welcome, partitioning, users, boot loader, and the ChoutesOS shell steps) |
| `scripts/` | Steps that run inside the new system (boot configuration, hardware setup, boot menu for other operating systems, root lock, Btrfs snapshots, application verification) |
| `branding/choutesos/` | Calamares branding: logo, icon, colours, stylesheet, the sidebar and navigation bar (QML), and the slideshow |

The files are packaged as `choutesos-calamares-config` by [choutes-pkgs](https://github.com/ChoutesOS/choutes-pkgs), which pins an exact commit of this repository.

## Defaults

- Btrfs with subvolumes, zstd compression, and `noatime` (ext4 and XFS are available, also with `noatime`), automatic partitioning offers disk encryption.
- Hardware setup: the installer keeps only the processor microcode of the processor vendor, removes the guest tools of virtual machines on real hardware (and keeps only the matching ones in a virtual machine), enables switcheroo-control on computers with two graphics processors, and enables weekly TRIM. What it found is written to the installation log.
- No account is created during installation. At the first start, [Plasma Setup](https://invent.kde.org/plasma/plasma-setup) asks for the language, keyboard, time zone, network, computer name, and creates the first account (with administrator rights and the `gamemode` group, so GameMode can raise the priority of games).
- On the installation medium the installer opens full screen as soon as the computer starts.
- Kernels: the XanMod kernel (`linux-xanmod-linux-bin-x64v2`, prebuilt by the XanMod project) is the default, and the Arch Linux LTS kernel (`linux-lts`) is installed as a recovery kernel. On processors without x86-64-v2, which the XanMod kernel needs, the LTS kernel becomes the default entry.
- Requirements checked on the welcome page: 40 GB of storage and 4 GB of memory.
- GRUB for UEFI and BIOS. The boot menu is hidden during normal startup; hold `Shift` or press `Esc` right after the firmware logo to show it and choose the LTS kernel or a fallback entry. When another operating system such as Windows is found during installation, the menu is shown at every startup instead. The firmware boot menu is not affected.
- Snapshots with Snapper on Btrfs installations.
- No internet connection is required. The Network page offers to install offline or to connect first (a Wi-Fi list from Plasma network management, or a network cable); the applications and packages are copied from the installation medium, and the installer checks that every mandatory application of the ChoutesOS manifest is present before it reports success.
- No swap partition by default; the system uses compressed memory (zram).

## Related repositories

- [choutesos](https://github.com/ChoutesOS/choutesos): official hub for bug reports, feature requests, and discussions
- [choutesos-iso](https://github.com/ChoutesOS/choutesos-iso): ISO build profile
- [choutesos-calamares-config](https://github.com/ChoutesOS/choutesos-calamares-config): installer configuration
- [choutes-pkgs](https://github.com/ChoutesOS/choutes-pkgs): package sources and pacman repository tooling

## Getting help and contributing

Report problems and ask questions in the [official hub](https://github.com/ChoutesOS/choutesos). To contribute, read the [contributing guide](https://github.com/ChoutesOS/.github/blob/main/CONTRIBUTING.md) and the [code of conduct](https://github.com/ChoutesOS/.github/blob/main/CODE_OF_CONDUCT.md).

## Independence

ChoutesOS is an independent project and is not affiliated with Arch Linux.

## License

Source code and documentation in this repository are licensed under the GNU General Public License, version 3 or (at your option) any later version. See [LICENSE](LICENSE).

The ChoutesOS name, logo and wallpapers are not covered by that license.
