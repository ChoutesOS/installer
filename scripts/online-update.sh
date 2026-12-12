#!/usr/bin/bash
# Online installation: the new system gets the newest Choutes Project updates (Choutes Project and
# Arch together, the same system update as Software), the Choutes Project kernel that suits the
# processor, and the other Flatpak applications of Choutes Project from Flathub, before its boot
# files are made. The main applications (ProtonPlus, Faugus Launcher, Haruna, Gwenview, Okular, and
# more, pack 230) are on the installation medium and come with the system; the others are installed
# now or after the installation, as chosen on the System page (apps=now|later).
# The kernel is the Choutes Project kernel chosen on the Kernel page (Modern or LTS); the Arch Linux
# LTS kernel of the medium is removed once it is installed. Laptops also get Snapshot (camera).
# Without the internet, Choutes Project is installed as it is on the medium (with the kernel of the
# medium); the other Flatpak applications are then installed by choutes-flatpak-apps.service at the
# first start with the internet, and Software offers the updates. Never fails the installation.
set -u
root="${1:-}"
[[ -n "${root}" && -d "${root}" ]] || { echo "online-update: no target root"; exit 0; }
list="${root}/usr/share/choutes/applications.json"
# What is being done now, shown under the games of the installer (show.qml reads this file).
status() { printf '[General]\nstatus=%s\n' "$*" > /run/choutes-install-status.conf 2>/dev/null || true; echo "online-update: $*"; }

# The helpers of the installation medium are not part of the installed system.
rm -f "${root}/usr/local/bin/choutes-medium" "${root}/usr/local/bin/choutes-wifi-join" \
      "${root}/etc/systemd/system/choutes-wifi-join.path" "${root}/etc/systemd/system/choutes-wifi-join.service" \
      "${root}/etc/systemd/system/multi-user.target.wants/choutes-wifi-join.path" \
      "${root}/etc/NetworkManager/conf.d/50-choutes-live-wifi.conf"

online=1
if ! grep -qx 'mode=online' /run/choutes-installer.conf 2>/dev/null; then
  echo "online-update: offline installation chosen"
  online=0
elif ! curl -fsSI --max-time 15 https://github.com >/dev/null 2>&1; then
  echo "online-update: not online"
  online=0
fi

# The applications that come later: a service of the new system installs them at the first start
# with the internet (it tries again every 10 minutes and removes itself when it is done). The
# applications that are already there (from the medium) are left as they are.
later() {
  install -d -m 755 "${root}/var/lib/choutes" "${root}/usr/lib/choutes" "${root}/etc/systemd/system/multi-user.target.wants"
  : > "${root}/var/lib/choutes/flatpak-pending"
  cat > "${root}/usr/lib/choutes/flatpak-apps" <<'APPS'
#!/usr/bin/bash
# Choutes Project: installs the Flatpak applications of Choutes Project from Flathub when the
# installation was made without the internet, or when they were chosen for after the installation.
# Run by choutes-flatpak-apps.service until it is done; applications already there are left alone.
set -u
list=/usr/share/choutes/applications.json
curl -fsSI --max-time 20 https://dl.flathub.org >/dev/null 2>&1 || { echo "not online yet"; exit 1; }
flatpak --system remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo || exit 1
flatpak --system config --set languages "en;ms" >/dev/null 2>&1 || true
mapfile -t all < <(python3 -c 'import json,sys; print("\n".join(a["id"] for a in json.load(open(sys.argv[1]))["flatpak"] if a["kind"] == "app"))' "${list}")
laptop=0
case "$(cat /sys/class/dmi/id/chassis_type 2>/dev/null)" in 8|9|10|11|14|30|31|32) laptop=1 ;; esac
ls /sys/class/power_supply/BAT* >/dev/null 2>&1 && laptop=1
(( laptop )) && all+=(org.gnome.Snapshot com.github.wwmm.easyeffects)
ids=()
for id in "${all[@]}"; do flatpak --system info "${id}" >/dev/null 2>&1 || ids+=("${id}"); done
if (( ${#ids[@]} )); then
  flatpak --system install -y --noninteractive flathub "${ids[@]}" || exit 1
fi
for v in $(flatpak --system list --runtime --columns=ref | sed -n 's|^org\.freedesktop\.Platform/x86_64/\([^/]*\)$|\1|p' | sort -u); do
  flatpak --system install -y --noninteractive flathub "org.freedesktop.Platform.VulkanLayer.MangoHud//${v}" >/dev/null 2>&1 || true
done
rm -f /var/lib/choutes/flatpak-pending
echo "The Flatpak applications of Choutes Project are installed."
APPS
  chmod 755 "${root}/usr/lib/choutes/flatpak-apps"
  cat > "${root}/etc/systemd/system/choutes-flatpak-apps.service" <<'UNIT'
[Unit]
Description=Choutes Project: install the other Flatpak applications (after the installation)
Wants=network-online.target
After=network-online.target
ConditionPathExists=/var/lib/choutes/flatpak-pending
StartLimitIntervalSec=0

[Service]
Type=oneshot
ExecStart=/usr/lib/choutes/flatpak-apps
Restart=on-failure
RestartSec=10min
Nice=10
IOSchedulingClass=idle

[Install]
WantedBy=multi-user.target
UNIT
  ln -sf ../choutes-flatpak-apps.service "${root}/etc/systemd/system/multi-user.target.wants/choutes-flatpak-apps.service"
  echo "online-update: the other Flatpak applications are installed at the first start with the internet"
}

if (( online == 0 )); then
  later
  echo "online-update: the updates come later in Software"
  exit 0
fi

# Name resolution inside the new system: the same as the live system (same network).
resolv="${root}/etc/resolv.conf"
backup=""
if [[ -e "${resolv}" || -L "${resolv}" ]]; then
  backup="$(mktemp -p "${root}/etc" .resolv.conf.choutes.XXXXXX)"
  rm -f "${backup}"
  mv "${resolv}" "${backup}"
fi
cat /etc/resolv.conf > "${resolv}" 2>/dev/null || true

finish() {
  # gpg-agent and dirmngr must not keep the new system busy (it is unmounted afterwards).
  chroot "${root}" gpgconf --homedir /etc/pacman.d/gnupg --kill all >/dev/null 2>&1 || true
  rm -f "${resolv}"
  if [[ -n "${backup}" ]]; then mv "${backup}" "${resolv}"; fi
}
trap finish EXIT

# The keyring of the new system (normally made at its first start).
if [[ ! -f "${root}/etc/pacman.d/gnupg/trustdb.gpg" ]]; then
  echo "online-update: preparing the package keyring"
  chroot "${root}" pacman-key --init >/dev/null 2>&1 && chroot "${root}" pacman-key --populate >/dev/null 2>&1 \
    || echo "online-update: the package keyring could not be prepared"
fi

if [[ -x "${root}/usr/lib/choutes/system-update" ]]; then
  status "Getting the newest updates of Choutes Project"
  if chroot "${root}" /usr/lib/choutes/system-update all; then
    echo "online-update: the new system is up to date"
  else
    echo "online-update: the updates could not be installed now; Software offers them later"
  fi
fi

# The kernel chosen on the Kernel page (kernel=modern|lts; Modern only on x86-64-v3 processors, the
# recommended one when nothing was chosen). Modern also gets the Choutes Project LTS kernel as the
# fallback in the boot menu. The Arch Linux LTS kernel of the medium is removed when the Choutes
# Project kernel is installed; it stays when the download failed, so the system always starts.
kernel="$(sed -n 's/^kernel=//p' /run/choutes-installer.conf 2>/dev/null | tail -n 1)"
v3=0; grep -qx 'level=v3' /run/choutes-cpu.conf 2>/dev/null && v3=1
if [[ "${kernel}" != "lts" && "${kernel}" != "modern" ]]; then
  kernel=lts; (( v3 )) && kernel=modern
fi
[[ "${kernel}" == "modern" && "${v3}" -eq 0 ]] && kernel=lts
# Pack 320 (directive §42.2.3): exactly one kernel track is installed, the one chosen from the processor.
if [[ "${kernel}" == "modern" ]]; then
  kmain=(choutesos-modern)
  status "Installing ChoutesOS Modern"
else
  kmain=(choutesos-lts)
  status "Installing ChoutesOS LTS"
fi
first="${kmain[0]}"
# The decision and its evidence (§42.2.1 point 6, §43.6 point 8), kept on the new system.
{ cat /run/choutes-cpu.log 2>/dev/null; echo "installed kernel track: ${first}"; } \
  > "${root}/var/log/choutes-kernel-choice.log" 2>/dev/null || true
# The private ChoutesOS build (pack 310): the kernels come with the installation medium
# (/opt/choutes-private/kernels, copied into the new system with everything else), never from the
# public repository; installed from there, then the folder is removed from the new system.
medium="${root}/opt/choutes-private/kernels"
from_medium() {
  local k files=()
  for k in "$@"; do
    files+=("$(ls "${medium}/${k}"-[0-9]*.pkg.tar.zst 2>/dev/null | head -n 1)")
  done
  [[ -n "${files[*]// /}" ]] || return 1
  chroot "${root}" pacman -U --needed --noconfirm "${files[@]#${root}}"
}
# Pack 235: the kernel on its own first, its headers in their own step (a header package that could
# not be downloaded kept the kernel away); a kernel package without its startup files is installed
# again; linux-lts of the medium goes only when the new kernel is complete.
kok=0
for attempt in 1 2 3; do
  if [[ -d "${medium}" ]]; then
    from_medium "${kmain[@]}" && { kok=1; break; }
  elif chroot "${root}" pacman -S --needed --noconfirm "${kmain[@]}"; then kok=1; break; fi
  echo "online-update: try ${attempt}: the kernel could not be installed"
  sleep 10
done
if (( kok )); then
  for k in "${kmain[@]}"; do
    if [[ ! -s "${root}/boot/vmlinuz-${k}" ]]; then
      echo "online-update: ${k} has no startup files; installing it again"
      chroot "${root}" pacman -S --noconfirm "${k}" || kok=0
    fi
  done
fi
complete=0
if (( kok )) && [[ -s "${root}/boot/vmlinuz-${first}" ]] && grep -qsx "${first}" "${root}"/usr/lib/modules/*/pkgbase; then
  complete=1
fi
if (( complete )); then
  echo "online-update: kernel ${kernel} installed (${kmain[*]})"
  for attempt in 1 2 3; do
    if { [[ -d "${medium}" ]] && from_medium "${first}-headers"; } || chroot "${root}" pacman -S --needed --noconfirm "${first}-headers"; then
      echo "online-update: ${first}-headers installed"; break
    fi
    (( attempt == 3 )) && echo "online-update: ${first}-headers could not be installed now; it comes with an update"
    sleep 10
  done
  old=()
  for p in linux-lts linux-lts-headers; do
    chroot "${root}" pacman -Q "${p}" >/dev/null 2>&1 && old+=("${p}")
  done
  if (( ${#old[@]} > 0 )); then
    if chroot "${root}" pacman -Rdd --noconfirm "${old[@]}"; then
      echo "online-update: ${old[*]} of the medium removed"
    else
      echo "online-update: ${old[*]} could not be removed; it stays after the Choutes Project kernel"
    fi
  fi
  if ! chroot "${root}" pacman -Q linux-lts >/dev/null 2>&1; then
    rm -f "${root}/boot/vmlinuz-linux-lts" "${root}/boot/initramfs-linux-lts.img" "${root}/boot/initramfs-linux-lts-fallback.img"
  fi
  install -d -m 755 "${root}/var/lib/choutes"
  if [[ "${kernel}" == "modern" ]]; then echo choutes; else echo lts; fi > "${root}/var/lib/choutes/kernel"
else
  echo "online-update: the Choutes Project kernel could not be installed; the kernel of the medium is used (the first system update installs it)"
fi

# NVIDIA graphics (pack 311, directive v12 §43.14): the NVIDIA driver of ChoutesOS for the kernels just
# installed, chosen by the card: 620 (open kernel modules) for Turing and newer, 580 for Maxwell, Pascal
# and Volta; older cards keep Nouveau. From the medium when it has the packages, otherwise online.
if (( complete )); then
  series=""
  while read -r id; do
    [[ "${id}" =~ ^[0-9a-f]{4}$ ]] || continue
    n=$((16#${id}))
    if (( n >= 0x1E00 )); then series=620; break; elif (( n >= 0x1340 )); then series=580; fi
  done < <(lspci -n 2>/dev/null | awk '$2 ~ /^03(00|02|80):$/ && $3 ~ /^10de:/ {split($3, a, ":"); print a[2]}')
  if [[ -n "${series}" ]]; then
    status "Installing the NVIDIA driver ${series}"
    mods=()
    for k in "${kmain[@]}"; do
      if [[ "${series}" == 620 ]]; then mods+=("${k}-nvidia-620xx-open-tkg"); else mods+=("${k}-nvidia-580xx-tkg"); fi
    done
    nvok=0
    if [[ -d "${medium}" ]]; then
      files=()
      for f in "${medium}"/*nvidia-"${series}"xx*.pkg.tar.zst; do
        [[ -f "${f}" ]] || continue
        b="$(basename "${f}")"
        case "${b}" in
          choutesos-*) for k in "${kmain[@]}"; do [[ "${b}" == "${k}-nvidia-"* ]] && files+=("${f#"${root}"}"); done ;;
          *) files+=("${f#"${root}"}") ;;
        esac
      done
      if (( ${#files[@]} )); then
        chroot "${root}" pacman -U --needed --noconfirm "${files[@]}" && nvok=1
        if (( ! nvok )); then   # without the 32-bit parts, when multilib is off
          mapfile -t files64 < <(printf '%s\n' "${files[@]}" | grep -v '/lib32-')
          chroot "${root}" pacman -U --needed --noconfirm "${files64[@]}" && nvok=1
        fi
      fi
    else
      chroot "${root}" pacman -S --needed --noconfirm "${mods[@]}" "nvidia-${series}xx-utils-tkg" "lib32-nvidia-${series}xx-utils-tkg" \
        "nvidia-${series}xx-settings-tkg" && nvok=1
    fi
    if (( nvok )); then
      chroot "${root}" mkinitcpio -P >/dev/null 2>&1 || true
      echo "online-update: NVIDIA driver ${series} installed"
    else
      echo "online-update: the NVIDIA driver could not be installed now; Settings > Drivers offers it"
    fi
  fi
fi
rm -rf "${root}/opt/choutes-private"

# Laptops (a battery, or a portable chassis): Snapshot, the camera application, from Flathub.
laptop=0
case "$(cat /sys/class/dmi/id/chassis_type 2>/dev/null)" in 8|9|10|11|14|30|31|32) laptop=1 ;; esac
ls /sys/class/power_supply/BAT* >/dev/null 2>&1 && laptop=1

# Chosen on the System page (pack 230): the main applications came with the system (from the
# medium); the others are installed in the background at the first start with the internet.
if grep -qx 'apps=later' "${root}/var/lib/choutes/installer-choices.conf" 2>/dev/null \
   && ! grep -qx 'desktop=none' "${root}/var/lib/choutes/installer-choices.conf" 2>/dev/null; then
  status "The other applications are installed after the installation"
  later
  list=""
fi

# The Flatpak applications from Flathub, into the Flatpak installation of the new system (flatpak of
# the live system writes there; the same way the medium was prepared before).
if grep -qx 'desktop=none' "${root}/var/lib/choutes/installer-choices.conf" 2>/dev/null; then
  echo "online-update: no desktop: the Flatpak applications are not installed (Software installs them later)"
elif [[ -f "${list}" ]]; then
  status "Preparing the applications from Flathub"
  export FLATPAK_SYSTEM_DIR="${root}/var/lib/flatpak"
  ok=1
  flatpak --system remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo || ok=0
  flatpak --system config --set languages "en;ms" >/dev/null 2>&1 || true
  mapfile -t listed < <(python3 -c 'import json,sys; print("\n".join(a["id"] + "\t" + a["name"] for a in json.load(open(sys.argv[1]))["flatpak"] if a["kind"] == "app"))' "${list}")
  # The main applications came from the medium with the system: only the others are downloaded.
  apps=()
  for entry in "${listed[@]}"; do
    flatpak --system info "${entry%%$'\t'*}" >/dev/null 2>&1 || apps+=("${entry}")
  done
  total=${#apps[@]}
  n=0
  if (( ok )); then
    for entry in "${apps[@]}"; do
      n=$((n + 1))
      id="${entry%%$'\t'*}"; name="${entry#*$'\t'}"
      status "Installing the applications: ${name} (${n} of ${total})"
      for attempt in 1 2 3; do
        flatpak --system install -y --noninteractive flathub "${id}" && break
        if (( attempt == 3 )); then ok=0; break; fi
        sleep 10
      done
    done
  fi
  if (( ok )); then
    for v in $(flatpak --system list --runtime --columns=ref | sed -n 's|^org\.freedesktop\.Platform/x86_64/\([^/]*\)$|\1|p' | sort -u); do
      flatpak --system install -y --noninteractive flathub "org.freedesktop.Platform.VulkanLayer.MangoHud//${v}" >/dev/null 2>&1 || true
    done
    if (( laptop )); then
      status "Installing the applications: Snapshot (camera)"
      flatpak --system install -y --noninteractive flathub org.gnome.Snapshot \
        || echo "online-update: Snapshot could not be installed; it is in Software"
      status "Installing the applications: EasyEffects (sound of the laptop speakers)"
      flatpak --system install -y --noninteractive flathub com.github.wwmm.easyeffects \
        || echo "online-update: EasyEffects could not be installed; it is in Software"
    fi
    status "The applications are installed"
  else
    echo "online-update: the applications could not all be installed now"
    later
  fi
  unset FLATPAK_SYSTEM_DIR
fi
exit 0
