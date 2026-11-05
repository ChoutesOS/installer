#!/usr/bin/bash
# Runs inside the new system, before the initramfs is built.
#
# Installs the NVIDIA driver that matches the graphics card, from the driver packages on
# the installation medium (/usr/share/choutesos/drivers), so no internet connection is
# needed:
#   - GeForce GTX 16, RTX 20 and newer (Turing and newer): NVIDIA open kernel modules
#     (driver set nvidia-open).
#   - GeForce GTX 750 to GTX 10, Titan V (Maxwell, Pascal, Volta): NVIDIA 580 legacy
#     driver (driver set nvidia-580xx).
#   - Older NVIDIA cards (Kepler, Fermi and earlier): the open source Nouveau driver,
#     which is part of the kernel and Mesa. NVIDIA no longer supports these cards, and
#     its last drivers for them are not maintained for current kernels.
# AMD and Intel graphics use the drivers of the kernel and Mesa that are always installed.
#
# A problem with the NVIDIA driver never stops the installation: the system then keeps
# the Nouveau driver, and the driver can be installed later.
set -u

drivers=/usr/share/choutesos/drivers
log() { echo "drivers: $*"; }
cleanup() { rm -rf "${drivers}"; }
trap cleanup EXIT

# PCI device IDs of NVIDIA display controllers (VGA, 3D and other display classes).
nvidia_ids="$(lspci -n -d 10de: 2>/dev/null | awk '$2 ~ /^03(00|02|80):$/ {split($3, id, ":"); print id[2]}')"
if [ -z "${nvidia_ids}" ]; then
  log "no NVIDIA graphics card found; no extra driver is needed"
  exit 0
fi
lspci -nn -d 10de: 2>/dev/null | grep -E '\[03(00|02|80)\]' | sed 's/^/drivers: found /'

# Generations by device ID: Kepler and older end at 0x12ff, Maxwell starts at 0x1340,
# Turing starts at 0x1e00. The 580 driver also supports Turing and newer, so it is used
# when any card needs it.
set_name=""
for id in ${nvidia_ids}; do
  dec=$((16#${id}))
  if [ "${dec}" -ge $((16#1e00)) ]; then
    [ -n "${set_name}" ] || set_name=nvidia-open
  elif [ "${dec}" -ge $((16#1340)) ]; then
    set_name=nvidia-580xx
  fi
done
if [ -z "${set_name}" ]; then
  log "this NVIDIA card is supported by the Nouveau driver only; keeping Nouveau"
  exit 0
fi

packages=("${drivers}/${set_name}"/*.pkg.tar.zst)
if [ ! -e "${packages[0]}" ]; then
  log "driver packages ${set_name} are not on the installation medium; keeping Nouveau"
  exit 0
fi

log "installing ${set_name} (${#packages[@]} packages)"
if ! pacman -U --noconfirm --needed "${packages[@]}"; then
  log "the driver packages could not be installed; keeping Nouveau"
  exit 0
fi

# DKMS builds the kernel module for every installed kernel. Without a module for the
# default kernel the driver cannot work, so it is removed again.
default_kernel=""
for moddir in /usr/lib/modules/*/; do
  [ "$(cat "${moddir}pkgbase" 2>/dev/null)" = "linux-xanmod-linux-bin-x64v2" ] && default_kernel="${moddir}"
done
if [ -z "${default_kernel}" ] || ! find "${default_kernel}" -name 'nvidia.ko*' | grep -q .; then
  log "the NVIDIA kernel module was not built for the default kernel; removing the driver and keeping Nouveau"
  mapfile -t names < <(pacman -Qqp "${packages[@]}" 2>/dev/null)
  installed=()
  for name in "${names[@]}"; do
    case "${name}" in
      *nvidia*) pacman -Q "${name}" >/dev/null 2>&1 && installed+=("${name}") ;;
    esac
  done
  [ ${#installed[@]} -eq 0 ] || pacman -Rdd --noconfirm "${installed[@]}" || true
  exit 0
fi
for moddir in /usr/lib/modules/*/; do
  find "${moddir}" -name 'nvidia.ko*' | grep -q . \
    && log "kernel module built for $(basename "${moddir}")" \
    || log "warning: no NVIDIA kernel module for $(basename "${moddir}")"
done

# Kernel mode setting for Wayland and the boot splash.
cat > /etc/modprobe.d/choutesos-nvidia.conf <<'EOF'
# Written by the ChoutesOS installer for the NVIDIA driver.
options nvidia_drm modeset=1 fbdev=1
EOF

# The kms hook would put Nouveau into the initramfs.
if [ -f /etc/mkinitcpio.conf ]; then
  sed -i -E '/^HOOKS=/ s/ kms( |\))/\1/' /etc/mkinitcpio.conf
fi

# Keep the video memory across suspend and hibernation.
for unit in nvidia-suspend.service nvidia-hibernate.service nvidia-resume.service; do
  if [ -f "/usr/lib/systemd/system/${unit}" ]; then
    systemctl enable "${unit}" || true
  fi
done

log "${set_name} installed"
exit 0
