#!/usr/bin/bash
# ChoutesOS installer: the ChoutesOS kernel (linux-choutes, one kernel for every 64-bit x86 processor, B68-B70).
# The live medium boots the same linux-choutes, so the new system already has it after the copy; this step
# checks that it is complete (boot files from the medium, modules, pkgbase) and installs it again from the
# medium when it is not, adds its headers, and installs the NVIDIA driver of ChoutesOS for the card (620
# for Turing and newer, 580 for Maxwell to Volta) from the medium. No other kernel is installed or kept.
# Offline: everything comes from the medium (/opt/choutes-private/kernels, copied with the system).
# Runs outside the new system; never fails the installation.
set -u
root="${1:-}"
[[ -n "${root}" && -d "${root}" ]] || { echo "install-kernel: no target root"; exit 0; }
status() { printf '[General]\nstatus=%s\n' "$*" > /run/choutes-install-status.conf 2>/dev/null || true; echo "install-kernel: $*"; }
kernel=linux-choutes
status "Installing the ChoutesOS kernel"
{ cat /run/choutes-cpu.log 2>/dev/null; echo "installed kernel: ${kernel} (one kernel for every processor)"; } \
  > "${root}/var/log/choutes-kernel-choice.log" 2>/dev/null || true

medium="${root}/opt/choutes-private/kernels"
pkgfile() { ls "${medium}/$1"-[0-9]*.pkg.tar.zst 2>/dev/null | head -n 1; }
install_pkgs() {   # package names; from the medium when it has them, otherwise from the repositories
  local files=() names=() p f
  for p in "$@"; do
    f="$(pkgfile "${p}")"
    if [[ -n "${f}" ]]; then files+=("${f#"${root}"}"); else names+=("${p}"); fi
  done
  if (( ${#files[@]} )); then chroot "${root}" pacman -U --needed --noconfirm "${files[@]}" || return 1; fi
  if (( ${#names[@]} )); then chroot "${root}" pacman -S --needed --noconfirm "${names[@]}" || return 1; fi
  return 0
}
complete() { [[ -s "${root}/boot/vmlinuz-${kernel}" ]] && grep -qsx "${kernel}" "${root}"/usr/lib/modules/*/pkgbase; }

for attempt in 1 2 3; do
  complete && break
  echo "install-kernel: try ${attempt}: ${kernel} is not complete; installing it from the medium"
  f="$(pkgfile "${kernel}")"
  if [[ -n "${f}" ]]; then chroot "${root}" pacman -U --noconfirm "${f#"${root}"}"; else chroot "${root}" pacman -S --noconfirm "${kernel}"; fi
  sleep 2
done
if ! complete; then
  echo "install-kernel: ${kernel} could not be completed"
  rm -rf "${root}/opt/choutes-private"
  exit 0
fi
echo "install-kernel: ${kernel} complete"
install_pkgs "${kernel}-headers" && echo "install-kernel: ${kernel}-headers installed" \
  || echo "install-kernel: ${kernel}-headers could not be installed now; it comes with an update"
if [[ -n "$(pkgfile choutes-kernel-tools)" ]] && install_pkgs choutes-kernel-tools; then
  echo "install-kernel: choutes-kernel-tools installed (the previous kernel stays bootable after updates)"
fi

# No other kernel: nothing else may be on the copied system (B70).
old=()
for p in linux-lts linux-lts-headers linux linux-headers choutesos-modern choutesos-modern-headers choutesos-lts choutesos-lts-headers; do
  chroot "${root}" pacman -Q "${p}" >/dev/null 2>&1 && old+=("${p}")
done
if (( ${#old[@]} )); then
  chroot "${root}" pacman -Rdd --noconfirm "${old[@]}" && echo "install-kernel: ${old[*]} removed" \
    || echo "install-kernel: ${old[*]} could not be removed"
fi
for k in linux-lts linux choutesos-modern choutesos-lts; do
  rm -f "${root}/boot/vmlinuz-${k}" "${root}/boot/initramfs-${k}.img" "${root}/boot/initramfs-${k}-fallback.img" "${root}/etc/mkinitcpio.d/${k}.preset"
done
install -d -m 755 "${root}/var/lib/choutes"
echo choutes > "${root}/var/lib/choutes/kernel"

# NVIDIA graphics: the driver of ChoutesOS for this kernel, chosen by the card; older cards keep Nouveau.
series=""
while read -r id; do
  [[ "${id}" =~ ^[0-9a-f]{4}$ ]] || continue
  n=$((16#${id}))
  if (( n >= 0x1E00 )); then series=620; break; elif (( n >= 0x1340 )); then series=580; fi
done < <(lspci -n 2>/dev/null | awk '$2 ~ /^03(00|02|80):$/ && $3 ~ /^10de:/ {split($3, a, ":"); print a[2]}')
if [[ -n "${series}" ]]; then
  status "Installing the NVIDIA driver ${series} for the ChoutesOS kernel"
  files=()
  for f in "${medium}"/*nvidia-"${series}"xx*.pkg.tar.zst; do
    [[ -f "${f}" ]] || continue
    b="$(basename "${f}")"
    case "${b}" in
      linux-*) [[ "${b}" == "${kernel}-nvidia-"* ]] && files+=("${f#"${root}"}") ;;
      *) files+=("${f#"${root}"}") ;;
    esac
  done
  nvok=0
  if (( ${#files[@]} )); then
    chroot "${root}" pacman -U --needed --noconfirm "${files[@]}" && nvok=1
    if (( ! nvok )); then   # without the 32-bit parts, when multilib is off
      mapfile -t files64 < <(printf '%s\n' "${files[@]}" | grep -v '/lib32-')
      chroot "${root}" pacman -U --needed --noconfirm "${files64[@]}" && nvok=1
    fi
  fi
  if (( nvok )); then
    chroot "${root}" mkinitcpio -P >/dev/null 2>&1 || true
    echo "install-kernel: NVIDIA driver ${series} installed"
  else
    echo "install-kernel: the NVIDIA driver could not be installed now; Settings > Drivers offers it"
  fi
fi
rm -rf "${root}/opt/choutes-private"
exit 0
