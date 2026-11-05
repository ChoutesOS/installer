#!/usr/bin/bash
# Runs inside the new system after /etc/default/grub is written.
# The GRUB menu stays hidden on computers with only ChoutesOS. When os-prober finds
# another operating system, for example Windows, the menu is shown so it can be chosen.
set -u

grub=/etc/default/grub
[ -f "${grub}" ] || exit 0
command -v os-prober >/dev/null 2>&1 || exit 0

others="$(os-prober 2>/dev/null | grep -v -i 'choutesos' || true)"
if [ -n "${others}" ]; then
  sed -i -E "s/^GRUB_TIMEOUT_STYLE=.*/GRUB_TIMEOUT_STYLE='menu'/; s/^GRUB_TIMEOUT=.*/GRUB_TIMEOUT='5'/" "${grub}"
  echo "Other operating systems found; the boot menu will be shown:"
  echo "${others}"
fi
exit 0
