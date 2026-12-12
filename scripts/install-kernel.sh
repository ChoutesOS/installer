#!/usr/bin/bash
# ChoutesOS installer: the ChoutesOS kernel for this processor, installed from the installation medium
# before anything else is downloaded, online or offline. ChoutesOS Modern on x86-64-v3 processors,
# ChoutesOS LTS on all others (the level that choutes-install read from the processor, in
# /run/choutes-cpu.conf). The kernels come with the medium (/opt/choutes-private/kernels, copied into the
# new system with everything else); the NVIDIA driver of ChoutesOS for the card (620 for Turing and newer,
# 580 for Maxwell to Volta) comes from there too. The kernel of the live medium (linux-lts) is removed
# once the ChoutesOS kernel is complete; it stays only if the ChoutesOS kernel could not be installed, so
# the computer always starts. Runs outside the new system; never fails the installation.
set -u
root="${1:-}"
[[ -n "${root}" && -d "${root}" ]] || { echo "install-kernel: no target root"; exit 0; }
status() { printf '[General]\nstatus=%s\n' "$*" > /run/choutes-install-status.conf 2>/dev/null || true; echo "install-kernel: $*"; }

v3=0; grep -qx 'level=v3' /run/choutes-cpu.conf 2>/dev/null && v3=1
if (( v3 )); then
  kernel=modern; first=choutesos-modern
  status "Installing the ChoutesOS kernel: Modern, for this processor"
else
  kernel=lts; first=choutesos-lts
  status "Installing the ChoutesOS kernel: LTS, for this processor"
fi
{ cat /run/choutes-cpu.log 2>/dev/null; echo "installed kernel track: ${first}"; } \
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

complete=0
for attempt in 1 2 3; do
  if install_pkgs "${first}"; then
    if [[ ! -s "${root}/boot/vmlinuz-${first}" ]]; then
      echo "install-kernel: ${first} has no start-up files; installing it again"
      f="$(pkgfile "${first}")"
      [[ -n "${f}" ]] && chroot "${root}" pacman -U --noconfirm "${f#"${root}"}"
    fi
    if [[ -s "${root}/boot/vmlinuz-${first}" ]] && grep -qsx "${first}" "${root}"/usr/lib/modules/*/pkgbase; then
      complete=1; break
    fi
  fi
  echo "install-kernel: try ${attempt}: the kernel could not be installed"
  sleep 5
done

if (( complete )); then
  echo "install-kernel: ${first} installed"
  install_pkgs "${first}-headers" && echo "install-kernel: ${first}-headers installed" \
    || echo "install-kernel: ${first}-headers could not be installed now; it comes with an update"
  old=()
  for p in linux-lts linux-lts-headers linux linux-headers; do
    chroot "${root}" pacman -Q "${p}" >/dev/null 2>&1 && old+=("${p}")
  done
  if (( ${#old[@]} )); then
    chroot "${root}" pacman -Rdd --noconfirm "${old[@]}" && echo "install-kernel: ${old[*]} of the live medium removed" \
      || echo "install-kernel: ${old[*]} could not be removed"
  fi
  for k in linux-lts linux; do
    chroot "${root}" pacman -Q "${k}" >/dev/null 2>&1 && continue
    rm -f "${root}/boot/vmlinuz-${k}" "${root}/boot/initramfs-${k}.img" "${root}/boot/initramfs-${k}-fallback.img"
  done
  install -d -m 755 "${root}/var/lib/choutes"
  if [[ "${kernel}" == modern ]]; then echo choutes; else echo lts; fi > "${root}/var/lib/choutes/kernel"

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
        choutesos-*) [[ "${b}" == "${first}-nvidia-"* ]] && files+=("${f#"${root}"}") ;;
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
else
  echo "install-kernel: the ChoutesOS kernel could not be installed; the kernel of the medium stays so the computer starts"
fi
rm -rf "${root}/opt/choutes-private"
exit 0
