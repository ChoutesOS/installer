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
rm -f /usr/local/bin/choutesos-live-setup \
      /usr/local/bin/choutesos-install \
      /usr/local/bin/choutesos-installer-session \
      /usr/local/bin/choutesos-remove-medium \
      /etc/systemd/system/choutesos-live-setup.service \
      /etc/systemd/system/multi-user.target.wants/choutesos-live-setup.service \
      /etc/systemd/system/choutesos-remove-medium.service \
      /etc/systemd/system/reboot.target.wants/choutesos-remove-medium.service

# The first user account is created at the first start by Plasma Setup, which also asks
# for the language, keyboard, time zone, network, and computer name. Without it the
# new system would have no account to log in with, so a missing Plasma Setup fails
# the installation.
if ! systemctl enable plasma-setup.service; then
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
printf '%%wheel ALL=(ALL:ALL) ALL\n' > /etc/sudoers.d/10-choutesos-wheel
chmod 440 /etc/sudoers.d/10-choutesos-wheel

# Kernel version files for GRUB. The live medium does not carry /boot from the packages,
# so recreate the <pkgbase>.kver files that kernel packages such as XanMod install.
for moddir in /usr/lib/modules/*/; do
  [ -f "${moddir}pkgbase" ] || continue
  pkgbase="$(cat "${moddir}pkgbase")"
  if pacman -Qlq "${pkgbase}" 2>/dev/null | grep -qx "/boot/${pkgbase}.kver"; then
    basename "${moddir}" > "/boot/${pkgbase}.kver"
  fi
done
exit 0
