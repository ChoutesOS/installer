#!/usr/bin/bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Choutes Project installer, last step before the disk is unmounted: a read-only copy of the
# freshly installed system (subvolume @factory), for Reset System. Only with the layout of the
# installer (btrfs, the system in the subvolume @); otherwise Reset System is not offered.
# A copy shares everything with the system until the system changes, so it costs no space at
# first. This step never stops the installation.
#   factory-snapshot.sh ROOT   (ROOT: where the new system is mounted)
set -u
root="${1:?the mount point of the new system}"
if [[ "$(findmnt -no FSTYPE "${root}")" != btrfs || "$(findmnt -no FSROOT "${root}")" != /@ ]]; then
  echo "The new system is not in the btrfs subvolume @: no factory copy (Reset System is not offered)."
  exit 0
fi
dev="$(findmnt -no SOURCE "${root}" | sed 's/\[.*\]$//')"
top="$(mktemp -d)"
if ! mount -o subvolid=5 "${dev}" "${top}"; then
  echo "The disk could not be opened: no factory copy."
  rmdir "${top}"
  exit 0
fi
# The mark first, so that it is in the copy too.
install -d "${root}/var/lib/choutesos"
date '+%Y-%m-%d' > "${root}/var/lib/choutesos/factory-image"
[[ -d "${top}/@factory" ]] && btrfs subvolume delete "${top}/@factory" >/dev/null 2>&1
sync
if btrfs subvolume snapshot -r "${top}/@" "${top}/@factory" >/dev/null; then
  echo "Factory copy made (@factory)."
else
  rm -f "${root}/var/lib/choutesos/factory-image"
  echo "The factory copy could not be made (Reset System is not offered)."
fi
sync
umount "${top}"
rmdir "${top}"
exit 0
