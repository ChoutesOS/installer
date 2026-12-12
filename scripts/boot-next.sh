#!/usr/bin/bash
# ChoutesOS installer, after the boot loader: the entry of ChoutesOS in the start-up menu of the computer
# (UEFI) is made first in the boot order and the next start, so the computer restarts into the new system by
# itself, with the USB stick still plugged in and nothing to press. BIOS computers start from the disk the
# installer chose. Never fails the installation.
set -u
[[ -d /sys/firmware/efi ]] || { echo "boot-next: BIOS computer, nothing to do"; exit 0; }
command -v efibootmgr >/dev/null 2>&1 || { echo "boot-next: efibootmgr missing"; exit 0; }
entry_of() {   # the number of the entry with exactly this label
  efibootmgr 2>/dev/null | awk -v want="$1" '
    match($0, /^Boot[0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f]\*? /) {
      id = substr($0, 5, 4); rest = substr($0, RLENGTH + 1); split(rest, part, "\t")
      label = part[1]; sub(/[ \t]+$/, "", label)
      if (label == want) { print id; exit }
    }'
}
entry=""
for label in "ChoutesOS" "ChoutesOS (GRUB)"; do
  entry="$(entry_of "${label}")"
  [[ -n "${entry}" ]] && break
done
[[ -n "${entry}" ]] || { echo "boot-next: no ChoutesOS entry found"; exit 0; }
order="$(efibootmgr 2>/dev/null | sed -n 's/^BootOrder: //p')"
rest="$(tr ',' '\n' <<<"${order}" | grep -vix "${entry}" | paste -sd, -)"
efibootmgr -q -o "${entry}${rest:+,${rest}}" || echo "boot-next: the boot order could not be changed"
efibootmgr -q -n "${entry}" && echo "boot-next: Boot${entry} is the next start" || echo "boot-next: the next start could not be set"
exit 0
