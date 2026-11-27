#!/usr/bin/bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Choutes Project installer: the choices of the System page go into the new system.
#   - /var/lib/choutes/installer-choices.conf: desktop, bootloader, server (read by post-install.sh,
#     boot-choice.sh, and online-update.sh, which run where /run of the installer is not visible).
#   - The download server: /etc/choutes/download-server (one server name per line, the first is
#     used first); /usr/lib/choutes/snapshot-server writes the servers of the fixed date into
#     /etc/pacman.d/choutes-snapshot, now and after every update of choutes-release.
#   - No desktop: the first-account helper of the text console (/usr/lib/choutes/first-account).
#   choices.sh ROOT
# Never fails the installation: without the file of the page, the defaults stay (KDE Plasma, GRUB,
# the Arch Linux Archive).
set -u
root="${1:-}"
[[ -n "${root}" && -d "${root}" ]] || { echo "choices: no target root"; exit 0; }
conf=/run/choutes-installer.conf
# QSettings writes a value with commas in quotes ("a,b,c").
value() { sed -n "s/^$1=//p" "${conf}" 2>/dev/null | tail -n 1 | sed 's/^"\(.*\)"$/\1/'; }
desktop="$(value desktop)"; [[ "${desktop}" == none ]] || desktop=plasma
boot="$(value bootloader)"; [[ "${boot}" == systemd-boot && -d /sys/firmware/efi ]] || boot=grub
server="$(value server)"; [[ "${server}" =~ ^(auto|choutes|archive|asia|europe|america)$ ]] || server=auto
order="$(value serverorder)"
install -d -m 755 "${root}/var/lib/choutes" "${root}/etc/choutes"
printf 'desktop=%s\nbootloader=%s\nserver=%s\n' "${desktop}" "${boot}" "${server}" > "${root}/var/lib/choutes/installer-choices.conf"
echo "choices: desktop ${desktop}, boot loader ${boot}, server ${server}"

# The download server: the chosen one first, then the others in the measured order; the Arch Linux
# Archive is always in the list.
{
  echo "# Choutes Project: the download servers, the first is used first (written by the installer)."
  echo "# Names: choutes, archive, asia, europe, america. After a change: sudo /usr/lib/choutes/snapshot-server"
  names=()
  [[ "${server}" != auto ]] && names+=("${server}")
  IFS=',' read -r -a measured <<<"${order}"
  for n in "${measured[@]}"; do [[ "${n}" =~ ^(choutes|archive|asia|europe|america)$ ]] && names+=("${n}"); done
  names+=(archive)
  printf '%s\n' "${names[@]}" | awk '!seen[$0]++'
} > "${root}/etc/choutes/download-server"
if [[ -x "${root}/usr/lib/choutes/snapshot-server" ]]; then
  chroot "${root}" /usr/lib/choutes/snapshot-server || echo "choices: the server list stays as it is"
fi

# No desktop: the account is made in the text console at the first start.
if [[ "${desktop}" == none ]]; then
  install -Dm755 /usr/lib/choutes/calamares/first-account.sh "${root}/usr/lib/choutes/first-account"
  cat > "${root}/etc/systemd/system/choutes-first-account.service" <<'UNIT'
[Unit]
Description=Choutes Project: make the first account (text console)
After=systemd-user-sessions.service plymouth-quit-wait.service systemd-vconsole-setup.service
Before=getty@tty1.service
ConditionPathExists=/var/lib/choutes/first-account

[Service]
Type=oneshot
ExecStart=/usr/lib/choutes/first-account
StandardInput=tty
StandardOutput=tty
StandardError=tty
TTYPath=/dev/tty1
TTYReset=yes
TTYVHangup=yes
TimeoutStartSec=infinity

[Install]
WantedBy=multi-user.target
UNIT
  : > "${root}/var/lib/choutes/first-account"
fi
exit 0
