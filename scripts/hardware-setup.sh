#!/usr/bin/bash
# Runs inside the new system after the GRUB settings are written and before the boot loader
# is installed. Adapts the new system to the computer it is installed on and writes what
# it found to the installation log. A problem here never stops the installation.
set -u
log() { echo "hardware: $*"; }

# Removes installed packages with their unneeded dependencies; their services are
# disabled first, because the live system enabled some of them.
remove_packages() {
  local installed=() pkg unit
  for pkg in "$@"; do
    pacman -Q "${pkg}" >/dev/null 2>&1 && installed+=("${pkg}")
  done
  [ ${#installed[@]} -gt 0 ] || return 0
  for pkg in "${installed[@]}"; do
    for unit in $(pacman -Qlq "${pkg}" | grep -E '^/usr/lib/systemd/system/[^/]+\.(service|socket|timer)$'); do
      systemctl disable "$(basename "${unit}")" >/dev/null 2>&1 || true
    done
  done
  if pacman -Rns --noconfirm "${installed[@]}" >/dev/null; then
    log "removed ${installed[*]}"
  else
    log "warning: could not remove ${installed[*]}"
  fi
}

vendor="$(awk -F': ' '/^vendor_id/ {print $2; exit}' /proc/cpuinfo)"
log "processor: $(awk -F': ' '/^model name/ {print $2; exit}' /proc/cpuinfo) (${vendor}, $(nproc) threads)"
log "memory: $(awk '/^MemTotal/ {printf "%.1f GiB", $2 / 1048576}' /proc/meminfo)"
mapfile -t gpus < <(lspci -nn 2>/dev/null | grep -E '\[03(00|02|80)\]')
for gpu in "${gpus[@]}"; do log "graphics: ${gpu#*: }"; done
while read -r name rota model; do
  [ -n "${name}" ] || continue
  if [ "${rota}" = "1" ]; then kind="hard disk"; else kind="SSD"; fi
  log "disk: ${name} (${kind}) ${model}"
done < <(lsblk -dno NAME,ROTA,MODEL -e 7,11 2>/dev/null)
virt="$(systemd-detect-virt --vm 2>/dev/null || true)"
[ -n "${virt}" ] || virt=none
log "virtual machine: ${virt}"

# Processor microcode: keep only the updates for this processor vendor.
case "${vendor}" in
  GenuineIntel) remove_packages amd-ucode ;;
  AuthenticAMD) remove_packages intel-ucode ;;
  *) log "unknown processor vendor; both microcode packages are kept" ;;
esac

# Guest tools: keep only those of the virtual machine in use; none on real hardware.
case "${virt}" in
  none) remove_packages qemu-guest-agent spice-vdagent open-vm-tools virtualbox-guest-utils ;;
  kvm|qemu) remove_packages open-vm-tools virtualbox-guest-utils ;;
  oracle) remove_packages qemu-guest-agent spice-vdagent open-vm-tools ;;
  vmware) remove_packages qemu-guest-agent spice-vdagent virtualbox-guest-utils ;;
  *) log "guest tools are kept" ;;
esac

# Laptops and desktops with two graphics processors: Plasma can start applications on
# the dedicated one ("Run using dedicated graphics card").
if [ "${#gpus[@]}" -ge 2 ] && [ "${virt}" = none ]; then
  systemctl enable switcheroo-control.service >/dev/null 2>&1 \
    && log "two graphics processors: switcheroo-control enabled" \
    || log "warning: could not enable switcheroo-control"
fi

# Weekly TRIM keeps SSDs fast; it does nothing on hard disks.
systemctl enable fstrim.timer >/dev/null 2>&1 && log "weekly TRIM enabled"

exit 0
