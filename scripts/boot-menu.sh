#!/usr/bin/bash
# Runs inside the new system after /etc/default/grub is written.
# The GRUB menu stays hidden on computers with only Choutes Project. When os-prober finds
# another operating system, for example Windows, the menu is shown so it can be chosen.
# On processors without x86-64-v2, which the XanMod kernel needs, the LTS kernel
# becomes the default entry.
set -u

grub=/etc/default/grub
[ -f "${grub}" ] || exit 0

flags=" $(grep -m1 '^flags' /proc/cpuinfo | cut -d: -f2) "
missing=""
for flag in cx16 lahf_lm popcnt sse4_1 sse4_2 ssse3; do
  case "${flags}" in *" ${flag} "*) ;; *) missing="${missing} ${flag}" ;; esac
done
if [ -n "${missing}" ] && [ -f /boot/vmlinuz-linux-lts ]; then
  sed -i -E "s|^GRUB_TOP_LEVEL=.*|GRUB_TOP_LEVEL='/boot/vmlinuz-linux-lts'|" "${grub}"
  echo "The processor does not support x86-64-v2 (missing:${missing}); the LTS kernel is the default."
fi

command -v os-prober >/dev/null 2>&1 || exit 0

others="$(os-prober 2>/dev/null | grep -v -i 'choutes' || true)"
if [ -n "${others}" ]; then
  sed -i -E "s/^GRUB_TIMEOUT_STYLE=.*/GRUB_TIMEOUT_STYLE='menu'/; s/^GRUB_TIMEOUT=.*/GRUB_TIMEOUT='5'/" "${grub}"
  echo "Other operating systems found; the boot menu will be shown:"
  echo "${others}"
fi
exit 0
