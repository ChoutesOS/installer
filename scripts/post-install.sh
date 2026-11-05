#!/usr/bin/bash
# Runs inside the new system after the user account exists and before the boot loader is installed.
set -u

# The live medium ships with an empty root password. Lock the account.
passwd -l root || true

if [ -f /etc/default/grub ]; then
  sed -i 's/^GRUB_DISTRIBUTOR=.*/GRUB_DISTRIBUTOR="ChoutesOS"/' /etc/default/grub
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

# Remove the live session helper.
rm -f /usr/local/bin/choutesos-live-setup \
      /etc/systemd/system/choutesos-live-setup.service \
      /etc/systemd/system/multi-user.target.wants/choutesos-live-setup.service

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
