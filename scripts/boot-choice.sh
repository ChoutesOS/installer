#!/usr/bin/bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Choutes Project installer: systemd-boot, when it was chosen on the System page. Runs inside the
# new system after GRUB is installed and named (bootloader, efi-label). GRUB stays installed as the
# fallback ("Choutes Project (GRUB)" in the startup menu of the computer).
#   - Every kernel also gets a unified kernel image (UKI: kernel, initramfs, microcode, and the
#     kernel command line in one file) in /boot/efi/EFI/Linux; systemd-boot starts it directly.
#     The initramfs images of GRUB stay, so GRUB can still start every kernel.
#   - /usr/lib/choutes/systemd-boot-sync (pacman hook) gives kernels installed later their UKI
#     and removes the UKI of a removed kernel.
#   - The menu stays hidden (timeout 0); with Windows on this disk it is shown for 5 seconds.
# Not done (GRUB stays the only boot loader, the installation goes on): a BIOS computer, disk
# encryption (the key file of the installer must not lie on the unencrypted EFI partition), too
# little room on the EFI partition, or any step that fails.
set -u
choices=/var/lib/choutes/installer-choices.conf
grep -qx 'bootloader=systemd-boot' "${choices}" 2>/dev/null || { echo "boot-choice: GRUB"; exit 0; }
esp=/boot/efi
fallback() { echo "boot-choice: $*; GRUB stays the boot loader"; exit 0; }
[[ -d /sys/firmware/efi ]] || fallback "not a UEFI computer"
mountpoint -q "${esp}" || fallback "the EFI partition is not at ${esp}"
command -v bootctl >/dev/null && command -v efibootmgr >/dev/null || fallback "bootctl or efibootmgr missing"
[[ -f /usr/lib/systemd/boot/efi/linuxx64.efi.stub ]] || fallback "the UKI stub of systemd is missing"
command -v ukify >/dev/null 2>&1 || command -v objcopy >/dev/null 2>&1 || fallback "neither ukify nor objcopy is installed"
rootsrc="$(findmnt -no SOURCE / | sed 's/\[.*\]$//')"
if [[ "$(lsblk -no TYPE "${rootsrc}" 2>/dev/null | head -n 1)" == crypt ]] || grep -q 'cryptdevice=\|rd.luks' /etc/default/grub 2>/dev/null; then
  fallback "disk encryption"
fi
free_mb="$(df -Pm "${esp}" | awk 'NR==2 {print $4}')"
nk="$(ls /etc/mkinitcpio.d/*.preset 2>/dev/null | wc -l)"
(( nk > 0 )) || fallback "no kernel preset"
(( free_mb > nk * 110 + 20 )) || fallback "only ${free_mb} MB free on the EFI partition"

# The kernel command line: the same as GRUB (root, Btrfs subvolume, quiet splash and the rest).
uuid="$(findmnt -no UUID /)"
subvol="$(findmnt -no FSROOT /)"
cmd_default="$(. /etc/default/grub 2>/dev/null; printf '%s' "${GRUB_CMDLINE_LINUX_DEFAULT:-quiet splash}")"
cmd_linux="$(. /etc/default/grub 2>/dev/null; printf '%s' "${GRUB_CMDLINE_LINUX:-}")"
line="root=UUID=${uuid} rw"
[[ -n "${subvol}" && "${subvol}" != / ]] && line="${line} rootflags=subvol=${subvol}"
line="${line} ${cmd_linux} ${cmd_default}"
install -d -m 755 /etc/kernel /etc/choutes
printf '%s\n' "$(tr -s ' ' <<<"${line}" | sed 's/ *$//')" > /etc/kernel/cmdline
echo "boot-choice: kernel command line: $(cat /etc/kernel/cmdline)"

# systemd-boot itself (the EFI variables are written below with efibootmgr).
if ! bootctl install --esp-path="${esp}" --no-variables --graceful >/dev/null 2>&1; then
  bootctl install --esp-path="${esp}" --no-variables || fallback "bootctl install failed"
fi
cat > /usr/lib/choutes/systemd-boot-sync <<'SYNC'
#!/usr/bin/bash
# Choutes Project with systemd-boot: every kernel preset of mkinitcpio also makes a unified kernel
# image (/boot/efi/EFI/Linux/choutes-KERNEL.efi); images of removed kernels are deleted; the entry
# that starts first is the modern Choutes Project kernel, otherwise the LTS one. Run by
# 95-choutes-systemd-boot.hook after kernels are installed or removed, and by the installer.
set -u
esp=/boot/efi
[[ -f /etc/choutes/bootloader ]] && grep -qx systemd-boot /etc/choutes/bootloader || exit 0
install -d -m 755 "${esp}/EFI/Linux"
changed=()
for preset in /etc/mkinitcpio.d/*.preset; do
  [[ -f "${preset}" ]] || continue
  k="$(basename "${preset}" .preset)"
  grep -q '^default_uki=' "${preset}" && continue
  printf '\n# Choutes Project (systemd-boot): a unified kernel image as well.\ndefault_uki="%s/EFI/Linux/choutes-%s.efi"\n' "${esp}" "${k}" >> "${preset}"
  changed+=("${k}")
done
for k in "${changed[@]}"; do
  mkinitcpio -p "${k}" || echo "systemd-boot-sync: the image of ${k} could not be made"
done
for uki in "${esp}"/EFI/Linux/choutes-*.efi; do
  [[ -f "${uki}" ]] || continue
  k="$(basename "${uki}" .efi)"; k="${k#choutes-}"
  [[ -f "/etc/mkinitcpio.d/${k}.preset" ]] || rm -f "${uki}"
done
for k in linux-choutesproject linux-choutesproject-lts linux-lts linux; do
  if [[ -f "${esp}/EFI/Linux/choutes-${k}.efi" ]]; then
    sed -i "s|^default .*|default choutes-${k}.efi|" "${esp}/loader/loader.conf" 2>/dev/null
    break
  fi
done
exit 0
SYNC
chmod 755 /usr/lib/choutes/systemd-boot-sync
install -d -m 755 /etc/pacman.d/hooks
cat > /etc/pacman.d/hooks/95-choutes-systemd-boot.hook <<'HOOK'
# Choutes Project with systemd-boot: unified kernel images for new kernels (see /usr/lib/choutes/systemd-boot-sync).
[Trigger]
Type = Path
Operation = Install
Operation = Upgrade
Operation = Remove
Target = usr/lib/modules/*/vmlinuz
Target = etc/mkinitcpio.d/*.preset

[Action]
Description = Updating the systemd-boot images of the kernels...
When = PostTransaction
Exec = /usr/lib/choutes/systemd-boot-sync
HOOK
printf 'systemd-boot\n' > /etc/choutes/bootloader

# The menu: hidden; shown 5 seconds when Windows is on this EFI partition (systemd-boot finds it).
timeout=0
[[ -d "${esp}/EFI/Microsoft" ]] && timeout=5
install -d -m 755 "${esp}/loader"
cat > "${esp}/loader/loader.conf" <<LOADER
# Choutes Project: the menu stays hidden; hold Space while the computer starts to see it.
default choutes-linux-lts.efi
timeout ${timeout}
console-mode keep
editor no
LOADER

# Every UKI now (also the presets that the kernel packages wrote).
for preset in /etc/mkinitcpio.d/*.preset; do
  [[ -f "${preset}.choutes-grub" ]] || cp -a "${preset}" "${preset}.choutes-grub"
done
/usr/lib/choutes/systemd-boot-sync
ls "${esp}"/EFI/Linux/choutes-*.efi >/dev/null 2>&1 || {
  for preset in /etc/mkinitcpio.d/*.preset; do [[ -f "${preset}.choutes-grub" ]] && mv -f "${preset}.choutes-grub" "${preset}"; done
  rm -f /etc/choutes/bootloader /etc/pacman.d/hooks/95-choutes-systemd-boot.hook
  fallback "no unified kernel image could be made"
}
rm -f /etc/mkinitcpio.d/*.preset.choutes-grub
systemctl enable systemd-boot-update.service >/dev/null 2>&1 || true

# The startup menu of the computer: "Choutes Project" (systemd-boot) first; GRUB as "Choutes Project (GRUB)".
part="$(findmnt -n -o SOURCE --target "${esp}" | head -1)"
disk="$(lsblk -n -o PKNAME "${part}" | head -1)"
number="$(cat "/sys/class/block/$(basename "$(readlink -f "${part}")")/partition" 2>/dev/null)"
if [[ -n "${disk}" && -n "${number}" ]]; then
  entries() { efibootmgr 2>/dev/null | grep -E "^Boot[0-9A-Fa-f]{4}\*? $1(\s|$)" | cut -c5-8; }
  grub_old="$(entries "Choutes Project" | head -1)"
  [[ -z "${grub_old}" ]] && grub_old="$(entries "Choutes-Project" | head -1)"
  grub_efi="$(find "${esp}/EFI/Choutes-Project" -maxdepth 1 -iname 'grub*.efi' -printf '%f\n' 2>/dev/null | head -1)"
  if [[ -n "${grub_efi}" ]] && efibootmgr -q -c -d "/dev/${disk}" -p "${number}" -L "Choutes Project (GRUB)" -l "\\EFI\\Choutes-Project\\${grub_efi}"; then
    [[ -n "${grub_old}" ]] && efibootmgr -q -b "${grub_old}" -B || true
  fi
  efibootmgr -q -c -d "/dev/${disk}" -p "${number}" -L "Choutes Project" -l '\EFI\systemd\systemd-bootx64.efi' \
    || echo "boot-choice: the startup entry could not be made; the fallback file EFI/BOOT/BOOTX64.EFI starts systemd-boot"
fi
echo "boot-choice: systemd-boot ($(ls "${esp}"/EFI/Linux/ | tr '\n' ' '))"
exit 0
