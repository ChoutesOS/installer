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
      /usr/local/bin/choutesos-start \
      /usr/local/share/choutes/Start.qml \
      /etc/choutes/installer-openbox.xml \
      /etc/choutes/installer-config/lxqt/lxqt.conf \
      /etc/systemd/system/choutesos-live-setup.service \
      /etc/systemd/system/multi-user.target.wants/choutesos-live-setup.service \
      /etc/systemd/system/choutesos-remove-medium.service \
      /etc/systemd/system/reboot.target.wants/choutesos-remove-medium.service

# Parts of the live medium that must not stay on the installed system: the keyring of pacman
# in memory, the journal in memory, no suspend, and the time and name service settings of the
# medium.
rm -rf /etc/systemd/system/etc-pacman.d-gnupg.mount \
       /etc/systemd/system/pacman-init.service \
       /etc/systemd/system/multi-user.target.wants/pacman-init.service \
       /etc/systemd/journald.conf.d/volatile-storage.conf \
       /etc/systemd/logind.conf.d/do-not-suspend.conf \
       /etc/systemd/resolved.conf.d/archiso.conf \
       /etc/systemd/system/systemd-time-wait-sync.service.d \
       /etc/systemd/system/time-sync.target.wants/systemd-time-wait-sync.service
# The keyring of pacman on the disk of the new system.
if [ ! -s /etc/pacman.d/gnupg/trustdb.gpg ] || [ ! -s /etc/pacman.d/gnupg/pubring.gpg ]; then
  rm -rf /etc/pacman.d/gnupg
  pacman-key --init && pacman-key --populate || { echo "The keyring of pacman could not be set up."; exit 1; }
fi

# The first account is created at the first start (choutesos-first-start), which also asks
# for the administrator password and the computer name. Without it the new system would have
# no account to log in with, so a missing first start fails the installation.
if ! systemctl enable choutes-first-start.service choutes-check-system.service choutes-autologin-once.service; then
  echo "The first start of Choutes Project is not installed; the new system would have no user account."
  exit 1
fi
install -dm755 /var/lib/choutes
echo "after installation" > /var/lib/choutes/first-start
# Light or dark, as chosen in the installer (dark when nothing was chosen).
install -dm755 /etc/choutes
if [ ! -f /etc/choutes/desktop.conf ]; then
  printf '[Desktop]\ntheme=dark\n' > /etc/choutes/desktop.conf
fi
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
