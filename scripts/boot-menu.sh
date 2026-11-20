#!/usr/bin/bash
# Runs inside the new system after /etc/default/grub is written.
# The GRUB menu stays hidden on computers with only Choutes Project. When os-prober finds
# another operating system, for example Windows, the menu is shown so it can be chosen.
# The modern Choutes Project kernel (x86-64-v3 processors, installed online) becomes the default
# entry when it is installed; otherwise the Choutes Project LTS kernel stays the default.
set -u

grub=/etc/default/grub
[ -f "${grub}" ] || exit 0

if [ -f /boot/vmlinuz-linux-choutesproject ]; then
  sed -i -E "s|^GRUB_TOP_LEVEL=.*|GRUB_TOP_LEVEL='/boot/vmlinuz-linux-choutesproject'|" "${grub}"
  echo "The modern Choutes Project kernel is the default."
fi

command -v os-prober >/dev/null 2>&1 || exit 0

others="$(os-prober 2>/dev/null | grep -v -i 'choutes' || true)"
if [ -n "${others}" ]; then
  sed -i -E "s/^GRUB_TIMEOUT_STYLE=.*/GRUB_TIMEOUT_STYLE='menu'/; s/^GRUB_TIMEOUT=.*/GRUB_TIMEOUT='5'/" "${grub}"
  echo "Other operating systems found; the boot menu will be shown:"
  echo "${others}"
fi
exit 0
