# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Choutes Project 2026.11.14

- The last page has one Restart Now button (on the page); the bar at the bottom shows none there.
- The slides show real screenshots of Choutes Project 2026.11.14: Welcome, the desktop, light and dark, the browser, Files, ONLYOFFICE, Software, fastfetch, Drivers, and System Settings, next to the game screenshots. The earlier pictures (memory, login screen, privacy, community) are removed; fourteen slides.
- New Network page: the state of the connection on the left (a pulsing emblem, purple while not connected, green when online, amber offline) with the two ways to install; the Wi-Fi networks, or what an offline installation means, on the right.
- The searches of the lists (languages, formats, cities, keyboard layouts) show only what matches, from the top of the list; nothing found is said plainly.
- The Summary page uses the Choutes Project design (the file is `summaryq.qml`, the name the module looks for).
- Location and Welcome: the lists of languages and formats open over the page (no list inside the scrolling page), and the chosen one has a tick.
- A read-only factory copy of the new system (`@factory`, btrfs only) is kept at the end of the installation, for Reset System.

### Choutes Project 2026.11.13

- New look for every page: Welcome, Location, Keyboard, and Summary are QML pages in the style of the Network page (one centred column, cards, the Choutes Project purple); the Partitions page gets the same fields, lists, and buttons.
- Welcome: no picture of the desktop any more; a searchable language list, what the computer still needs, and what makes Choutes Project different.
- Location: region and city lists with search, and searchable lists for the language of the system and the formats. No GeoIP lookup.
- Keyboard: searchable layouts, variants, a field to try the keyboard, and the keyboard model.
- Summary: one card for every step and a clear notice before the disk is changed.
- Network page: going online is recommended and chosen first; staying offline shows a warning before it is allowed.
- The bar of the installer has a web browser (when online) and GParted (before the installation starts); GParted is removed from the installed system.
- New texts on the slides and the last page; the mascot jumps for joy on the last page.
- The installer is named Choutes Project everywhere, with the new logo.
- New Network page: two clear choices (install offline or connect to the internet), a Wi-Fi list with signal bars and security, Wi-Fi on and off, a password field with Show and Hide, a clear message when the password is wrong (the wrong password is not kept), Forget for saved networks, and Disconnect.
- The Multimedia page is removed: multimedia codecs are always installed.
- Last page: the mascot of Choutes Project celebrates while the computer restarts by itself; Stay in the Live System is removed.
- The entry of the new system in the startup menu of the computer is named Choutes Project (`efi-label.sh`); the boot loader folder is `EFI/Choutes-Project`.

### Choutes Project 2026.11.07

- Online installation: with "Connect to the internet" chosen and the computer online, the new system gets the newest Choutes Project updates before its boot files are made (`online-update.sh`).
- New last page (`finishedq`, `finished.qml`): after a successful installation the computer restarts by itself after 15 seconds, with a countdown; Restart Now and Stay in the Live System. Nothing restarts after a failure.
- New welcome picture of the Choutes Project desktop; the slides show the Choutes Project Store, the new desktop, and the corrected login screen clock.
- README: the trademark notice of other projects is removed.

### Changed

- The disk step no longer chooses "Erase disk" in advance. When Calamares finds another operating system (for example Windows) with os-prober, "Install alongside" is offered to keep it and start both; nothing is erased without choosing it.
- `GRUB_DISABLE_OS_PROBER=false` is written by `grubcfg` before the boot loader is installed, so other operating systems get their own boot menu entries.
- The slides about updates and applications describe the Choutes Project App Store, which replaces Bazaar and Software Update.
- New slideshow with fifteen slides made from screenshots of Choutes Project (Welcome, the desktop, light and dark themes, the App Store, the system and its memory use, Driver Manager, updates, the login screen) and of games played on Choutes Project; the App Store now installs from Flathub and the AUR, and tells about updates and new Choutes Project versions in the background.

### Removed

- The partner slide.

## [2026.11.06] - 2026-11-06

First release of Choutes Project.

### Changed

- The welcome page shows the Choutes Project desktop instead of a second logo.
- The Software Update slide and its text name the sources "Choutes Project updates" and "Arch updates", as Software Update does.

### Added

- Repository documentation, license, and changelog.
- Links to the Choutes Project Discord server and donation page, and a Sponsor button through `FUNDING.yml`.
- Installer sequence, module configuration, post-installation scripts, Choutes Project branding, and slideshow.
- Hidden GRUB menu during normal startup, with recovery entries kept.
- XanMod as the default kernel and the LTS kernel as a recovery kernel; both are copied from the installation medium.
- Boot menu shown automatically when another operating system is installed.
- Redesigned installer branding: larger window, stylesheet, welcome banner, and a new slideshow with Choutes Project wallpapers.
- Network page (`notesqml@network`, `branding/choutes/network.qml`): install offline, or connect to a Wi-Fi network or a network cable first; it shows the connection state.
- Verification of every mandatory application of the Choutes Project manifest (Flatpak applications, their runtimes, extensions, the Flathub remote, and native packages) before the installer reports success.
- The LTS kernel becomes the default boot entry on processors without x86-64-v2.
- Hardware setup step: processor microcode of the processor vendor only, guest tools only in the matching virtual machine, switcheroo-control on computers with two graphics processors, weekly TRIM, and a hardware summary in the installation log.
- `noatime` mount option for all file systems of the new system.
- The first account is created at the first start with Plasma Setup instead of during installation; it is a member of the administrator group `wheel` and of the `gamemode` group.

### Changed

- Slideshow: real screenshots of Choutes Project on the desktop, games, and performance slides; new Driver Manager and Software Update slides.
- New Multimedia page: "Install multimedia codecs" (chosen by default); without it, the codec packages that nothing else needs are removed after the installation.
- Sidebar: the version is centred and easier to read; the About button is removed, so a longer version no longer overlaps it.
- The installer shows the version of the installation medium (`VERSION_ID` of `os-release`) instead of a fixed version.
- Network page: the Wi-Fi panel is always shown when "Connect to the internet" is chosen; it lists the Wi-Fi networks, offers to turn Wi-Fi on, or explains what to do on computers without a Wi-Fi adapter.
- New slideshow: twelve slides with new artwork (desktop, applications, app store, gaming, games, performance, drivers, updates, security, LongVek MC, community), animated transitions, a slide counter, and a progress line.
- The Support button and the support links of the installer point to the Choutes Project Discord server and choutes.com.
- README: help and bug reports through the Choutes Project Discord server.
- The navigation buttons follow the Plasma button style (icon, thin border, purple border for the main action). With "Connect to the internet" chosen on the Network page, Next is available only once the computer is online.
- The last page has only a Restart Now button; the computer always restarts when the installer closes.
- The Network page uses Choutes Project line icons.
- New slideshow artwork, and a slide for LongVek MC, a friend of Choutes Project.
- No kernel, udev, or cursor output before the boot splash on the installed system.
- The installer window fills the screen.
- The installer no longer has a Users page.
- Installation requirements: 40 GB of storage and 4 GB of memory.
- New installer design: a sidebar with the Choutes Project logo and a step indicator, a navigation bar with the installation progress, a full-size slideshow, and the Choutes Project logo on the welcome page.
- The slideshow names ProtonPlus, which replaces ProtonUp-Qt.
- The installer is removed from the new system as the final step, after the boot loader is installed.

### Fixed

- The application check reported the MangoHud Vulkan layer as missing although it was installed: the layer is installed once for every runtime version, and an ID with several branches is ambiguous for `flatpak info`. The check now compares the installed lists.
- Installation failed with "Failed to load preset: /etc/mkinitcpio.d/linux.preset": the initcpio module built only the kernel named `linux`, which Choutes Project no longer installs. It now builds the initramfs of every installed kernel.

- The GRUB menu was shown at every startup because the values of the existing `/etc/default/grub` took precedence over the installer defaults (`always_use_defaults`).
