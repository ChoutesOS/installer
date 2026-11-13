#!/usr/bin/bash
# Runs inside the new system, after the hooks are written and before the initramfs is built.
set -u

# Remove the live medium initramfs configuration.
rm -f /etc/mkinitcpio.conf.d/archiso.conf
# The firmware logo of this computer in the boot splash (before the boot images are made).
[ -x /usr/lib/choutesos/firmware-logo ] && /usr/lib/choutesos/firmware-logo || true

# Add the Plymouth boot splash hook after udev.
if [ -f /etc/mkinitcpio.conf ] && ! grep -Eq '^HOOKS=.*plymouth' /etc/mkinitcpio.conf; then
  sed -i -E '/^HOOKS=/ s/\budev\b/udev plymouth/' /etc/mkinitcpio.conf
fi
exit 0
