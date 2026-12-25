#!/usr/bin/bash
# The entry of the new system in the startup menu of the computer (UEFI) is "ChoutesOS", after
# the boot loader folder EFI/ChoutesOS. Entries with the earlier names ("Choutes-Project",
# "Choutes Project") left by an earlier installation are removed, only once a ChoutesOS
# entry exists. On BIOS computers, and when anything is unexpected, nothing is changed.
# Never fails the installation.
set -u
[[ -d /sys/firmware/efi ]] || { echo "efi-label: BIOS computer, nothing to do"; exit 0; }
command -v efibootmgr >/dev/null 2>&1 || { echo "efi-label: efibootmgr missing"; exit 0; }

entries() { efibootmgr 2>/dev/null | grep -E "^Boot[0-9A-Fa-f]{4}\*? $1(\s|$)" | cut -c5-8; }
[[ -n "$(entries "ChoutesOS")" ]] || { echo "efi-label: no ChoutesOS entry, nothing removed"; exit 0; }
for old in $(entries "Choutes-Project") $(entries "Choutes Project"); do
  efibootmgr -q -b "${old}" -B && echo "efi-label: removed old entry Boot${old}" || true
done
for dir in /boot/efi /efi /boot; do
  [[ -d "${dir}/EFI/Choutes-Project" && -d "${dir}/EFI/ChoutesOS" ]] && rm -rf "${dir}/EFI/Choutes-Project"
done
exit 0
