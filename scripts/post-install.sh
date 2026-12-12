#!/usr/bin/bash
# Runs inside the new system after the user account exists and before the boot loader is installed.
set -u

# The live medium ships with an empty root password. Lock the account.
passwd -l root || true

if [ -f /etc/default/grub ]; then
  sed -i 's/^GRUB_DISTRIBUTOR=.*/GRUB_DISTRIBUTOR="Choutes Project"/' /etc/default/grub
  # Detect other installed operating systems, for example Windows.
  if grep -Eq '^#?GRUB_DISABLE_OS_PROBER=' /etc/default/grub; then
    sed -i -E 's/^#?GRUB_DISABLE_OS_PROBER=.*/GRUB_DISABLE_OS_PROBER=false/' /etc/default/grub
  else
    echo 'GRUB_DISABLE_OS_PROBER=false' >> /etc/default/grub
  fi
fi

# Snapshots on Btrfs.
if [ "$(findmnt -no FSTYPE /)" = "btrfs" ] && command -v snapper >/dev/null 2>&1; then
  snapper --no-dbus -c root create-config / || true
  systemctl enable snapper-timeline.timer snapper-cleanup.timer || true
fi

# Remove the live session helpers.
rm -f /usr/local/bin/choutes-live-setup \
      /usr/local/bin/choutes-install \
      /usr/local/bin/choutes-installer-session \
      /usr/local/bin/choutes-remove-medium \
      /etc/systemd/system/choutes-live-setup.service \
      /etc/systemd/system/multi-user.target.wants/choutes-live-setup.service \
      /etc/systemd/system/choutes-remove-medium.service \
      /etc/systemd/system/reboot.target.wants/choutes-remove-medium.service

# The first user account is created at the first start by Plasma Setup, which also asks
# for the language, keyboard, time zone, network, and computer name. Without it the
# new system would have no account to log in with, so a missing Plasma Setup fails
# the installation.
# No desktop (System page): no login screen and no Plasma Setup; the first account is made in the
# text console at the first start (choutes-first-account). KDE Plasma stays installed.
# Pack 321: the account is made in ChoutesOS Setup (Account step, directive §9.8, §39: local account only);
# the first start must not ask again.
first_user="$(awk -F: '$3 >= 1000 && $3 < 60000 {print $1; exit}' /etc/passwd)"
if [ -n "${first_user}" ]; then
  systemctl disable plasma-setup.service choutes-first-start.service choutes-first-account.service >/dev/null 2>&1 || true
  rm -f /var/lib/choutes/first-start
  echo "The account ${first_user} was made in ChoutesOS Setup; the first start does not ask again."
elif grep -qx 'desktop=none' /var/lib/choutes/installer-choices.conf 2>/dev/null; then
  systemctl disable sddm.service >/dev/null 2>&1 || true
  systemctl set-default multi-user.target
  if ! systemctl enable choutes-first-account.service; then
    echo "The first-account helper is missing; the new system would have no user account."
    exit 1
  fi
  echo "No desktop: the first account is made in the text console at the first start."
elif ! systemctl enable plasma-setup.service; then
  echo "Plasma Setup is not installed; the new system would have no user account."
  exit 1
fi
# Groups of the account created by Plasma Setup (only groups that exist).
groups=""
for group in wheel audio video storage optical input lp gamemode; do
  getent group "${group}" >/dev/null && groups="${groups:+${groups},}${group}"
done
setuprc=/etc/xdg/plasmasetuprc
if [ -f "${setuprc}" ] && grep -q '^UserGroups=' "${setuprc}"; then
  sed -i "s/^UserGroups=.*/UserGroups=${groups}/" "${setuprc}"
else
  printf '[Accounts]\nUserGroups=%s\n' "${groups}" >> "${setuprc}"
fi
echo "Plasma Setup creates the first account with the groups ${groups}."
# Members of wheel may use sudo with their own password.
install -dm750 /etc/sudoers.d
printf '%%wheel ALL=(ALL:ALL) ALL\n' > /etc/sudoers.d/10-choutes-wheel
chmod 440 /etc/sudoers.d/10-choutes-wheel

# Kernel version files for GRUB. The live medium does not carry /boot from the packages,
# so recreate the <pkgbase>.kver files that some kernel packages install.
for moddir in /usr/lib/modules/*/; do
  [ -f "${moddir}pkgbase" ] || continue
  pkgbase="$(cat "${moddir}pkgbase")"
  if pacman -Qlq "${pkgbase}" 2>/dev/null | grep -qx "/boot/${pkgbase}.kver"; then
    basename "${moddir}" > "/boot/${pkgbase}.kver"
  fi
done
exit 0
