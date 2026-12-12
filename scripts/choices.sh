#!/usr/bin/bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Choutes Project installer: the choices of the System page go into the new system.
#   - /var/lib/choutes/installer-choices.conf: desktop (always plasma), bootloader, server (read by post-install.sh,
#     boot-choice.sh, and online-update.sh, which run where /run of the installer is not visible).
#   - The download server: the Choutes Project mirror (repo.choutes.com), with the Arch Linux
#     Archive as the fallback; no choice (the maintainer, pack 225). /etc/choutes/download-server
#     names it; /usr/lib/choutes/snapshot-server writes the servers of the fixed date into
#     /etc/pacman.d/choutes-snapshot, now and after every update of choutes-release.
#   choices.sh ROOT
# Never fails the installation: without the file of the page, the defaults stay (KDE Plasma, GRUB,
# the Choutes Project mirror).
set -u
root="${1:-}"
[[ -n "${root}" && -d "${root}" ]] || { echo "choices: no target root"; exit 0; }
conf=/run/choutes-installer.conf
# QSettings writes a value with commas in quotes ("a,b,c").
value() { sed -n "s/^$1=//p" "${conf}" 2>/dev/null | tail -n 1 | sed 's/^"\(.*\)"$/\1/'; }
desktop=plasma  # KDE Plasma only (pack 221)
boot="$(value bootloader)"; [[ "${boot}" == systemd-boot && -d /sys/firmware/efi ]] || boot=grub
server=choutes  # the Choutes Project mirror only (pack 225); the Arch Linux Archive is the fallback
apps="$(value apps)"; [[ "${apps}" == later ]] || apps=now   # the other Flatpak applications (pack 230)
install -d -m 755 "${root}/var/lib/choutes" "${root}/etc/choutes"
printf 'desktop=%s\nbootloader=%s\nserver=%s\napps=%s\n' "${desktop}" "${boot}" "${server}" "${apps}" > "${root}/var/lib/choutes/installer-choices.conf"
echo "choices: desktop ${desktop}, boot loader ${boot}, server ${server}, applications ${apps}"

# Pack 321: the Desktop step (taskbar style and light or dark) for every account of the new system;
# the taskbar of the desktop layout and /usr/lib/choutes/setup-theme read it.
style="$(value desktopStyle)"; [[ "${style}" == win10 ]] || style=win11
theme="$(value theme)"; [[ "${theme}" == light ]] || theme=dark
install -d -m 755 "${root}/etc/xdg"
printf '[Setup]\nTaskbarStyle=%s\nTheme=%s\n' "${style}" "${theme}" > "${root}/etc/xdg/choutesrc"
echo "choices: taskbar ${style}, theme ${theme}"

# The download server: the Choutes Project mirror; snapshot-server adds the Arch Linux Archive last.
{
  echo "# Choutes Project: the download servers, the first is used first (written by the installer)."
  echo "# The Choutes Project mirror; the Arch Linux Archive is always added last as the fallback."
  echo choutes
} > "${root}/etc/choutes/download-server"
if [[ -x "${root}/usr/lib/choutes/snapshot-server" ]]; then
  chroot "${root}" /usr/lib/choutes/snapshot-server || echo "choices: the server list stays as it is"
fi

exit 0
