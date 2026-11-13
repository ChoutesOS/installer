#!/usr/bin/bash
# The entry of the new system in the startup menu of the computer (UEFI): Calamares names it
# after the boot loader folder (Choutes-Project, without spaces). This adds the same entry
# with the name "Choutes Project", first in the boot order, and removes the old one only
# after the new one exists. On BIOS computers, and when anything is unexpected, nothing is
# changed. Never fails the installation.
set -u
old_label="Choutes-Project"
new_label="Choutes Project"
[[ -d /sys/firmware/efi ]] || { echo "efi-label: BIOS computer, nothing to do"; exit 0; }
command -v efibootmgr >/dev/null 2>&1 || { echo "efi-label: efibootmgr missing"; exit 0; }

entries() { efibootmgr 2>/dev/null | grep -E "^Boot[0-9A-Fa-f]{4}\*? $1(\s|$)" | cut -c5-8; }
old="$(entries "${old_label}" | head -1)"
[[ -n "${old}" ]] || { echo "efi-label: no entry ${old_label}"; exit 0; }
if [[ -n "$(entries "${new_label}")" ]]; then
  echo "efi-label: an entry ${new_label} exists already"; exit 0
fi

# The EFI system partition with the boot loader folder.
esp=""
for dir in /boot/efi /efi /boot; do
  if [[ -d "${dir}/EFI/${old_label}" ]]; then esp="${dir}"; break; fi
done
[[ -n "${esp}" ]] || { echo "efi-label: boot loader folder not found"; exit 0; }
loader="$(find "${esp}/EFI/${old_label}" -maxdepth 1 -iname 'grub*.efi' -printf '%f\n' | head -1)"
[[ -n "${loader}" ]] || { echo "efi-label: boot loader not found"; exit 0; }
part="$(findmnt -n -o SOURCE --target "${esp}" | head -1)"
[[ -b "${part}" ]] || { echo "efi-label: partition of ${esp} not found"; exit 0; }
disk="$(lsblk -n -o PKNAME "${part}" | head -1)"
number="$(cat "/sys/class/block/$(basename "$(readlink -f "${part}")")/partition" 2>/dev/null)"
[[ -n "${disk}" && -n "${number}" ]] || { echo "efi-label: disk of ${part} not found"; exit 0; }

if efibootmgr -q -c -d "/dev/${disk}" -p "${number}" -L "${new_label}" -l "\\EFI\\${old_label}\\${loader}"; then
  if [[ -n "$(entries "${new_label}")" ]]; then
    efibootmgr -q -b "${old}" -B || true
    echo "efi-label: startup menu entry ${new_label}"
  fi
else
  echo "efi-label: the entry could not be renamed; ${old_label} stays"
fi
exit 0
